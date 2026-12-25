// Turns drawings made of simple shapes into sculpted models: same-coloured shapes melt together, hard edges get
// bevels, hidden surfaces go, soft shadows are painted into the creases, and the result is packed small.
//
//   sculpt recipes.txt out-folder [cache-folder]
//
// recipes.txt:  M <key> <pet|prop>
//               P <E|S|B|C|W> size(3) cframe(12) rgb(3) material transparency reflectance tag limb form
// Things face -Z. Shapes are Roblox's: E ellipsoid, S ball, B block, C cylinder along X, W wedge.
// `form` replaces the shape: "T x,y,z,r;… flat cut cut" a tube through points (cut: "x,y,z", the direction in which a
// straight cut looks, or "-"), "H radius,thick,tall" a hoop lying flat,
// "P" paint on the skin, "C x,y" the same minus the shape itself moved by x, y.
#include "vendor/meshoptimizer.h"
#include <algorithm>
#include <atomic>
#include <cfloat>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <functional>
#include <map>
#include <mutex>
#include <sstream>
#include <string>
#include <thread>
#include <vector>
using std::max;
using std::min;
using std::string;
using std::vector;

static const char *VERSION = "v17"; // part of the cache key

struct V {
  float x = 0, y = 0, z = 0;
  V() {}
  V(float a, float b, float c) : x(a), y(b), z(c) {}
  V operator+(V o) const { return {x + o.x, y + o.y, z + o.z}; }
  V operator-(V o) const { return {x - o.x, y - o.y, z - o.z}; }
  V operator*(float s) const { return {x * s, y * s, z * s}; }
  V operator*(V o) const { return {x * o.x, y * o.y, z * o.z}; }
  V operator/(V o) const { return {x / o.x, y / o.y, z / o.z}; }
  float &operator[](int i) { return i == 0 ? x : i == 1 ? y : z; }
  float operator[](int i) const { return i == 0 ? x : i == 1 ? y : z; }
};
static float dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static V cross(V a, V b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
static float len(V a) { return std::sqrt(dot(a, a)); }
static V unit(V a) {
  float l = len(a);
  return l > 1e-12f ? a * (1 / l) : V(0, 1, 0);
}
static float clamp(float v, float a, float b) { return v < a ? a : v > b ? b : v; }
static V vmin(V a, V b) { return {min(a.x, b.x), min(a.y, b.y), min(a.z, b.z)}; }
static V vmax(V a, V b) { return {max(a.x, b.x), max(a.y, b.y), max(a.z, b.z)}; }

struct Prim {
  char shape;
  V h;    // half size
  float r[9]; // rotation, row by row
  V t;
  int rgb[3];
  string material, tag, limb;
  float clear, refl;
  V lo, hi; // bounds
  int index;
  vector<std::pair<V, float>> tube; // T
  float flat = 1;
  V cut[2]; // where a stripe ends: the way out of the shape at its first and last point, or nothing
  bool cuts[2] = {false, false};
  V bite; // C: how far the part that is taken away has moved
  bool painted = false, bitten = false;
  float ring = 0; // H: h.x is half the thickness, h.y half the height
  vector<V> outline; // a drawn outline x,y instead of the plain shape (props of the map only) …
  char along = 0;    // … turned around local x or y, or as thick as local z
  float thin() const { return shape == 'H' ? min(h.x, h.y) : min(h.x, min(h.y, h.z)); }
  V in(V p) const { // into the shape's own space
    V d = p - t;
    return {r[0] * d.x + r[3] * d.y + r[6] * d.z, r[1] * d.x + r[4] * d.y + r[7] * d.z, r[2] * d.x + r[5] * d.y + r[8] * d.z};
  }
  V turn(V p) const { return {r[0] * p.x + r[1] * p.y + r[2] * p.z, r[3] * p.x + r[4] * p.y + r[5] * p.z, r[6] * p.x + r[7] * p.y + r[8] * p.z}; }
  V out(V p) const { return turn(p) + t; }
  bool round() const { return shape == 'E' || shape == 'S' || shape == 'T'; }
  void bounds() {
    if (shape == 'T') {
      lo = V(1e9, 1e9, 1e9);
      hi = V(-1e9, -1e9, -1e9);
      for (auto &q : tube) {
        lo = vmin(lo, q.first - V(1, 1, 1) * q.second);
        hi = vmax(hi, q.first + V(1, 1, 1) * q.second);
      }
      t = (lo + hi) * 0.5f;
      return;
    }
    V e;
    if (!outline.empty()) {
      lo = V(1e9, 1e9, 1e9);
      hi = V(-1e9, -1e9, -1e9);
      for (V o : outline)
        for (int k = 0; k < 4; k++) {
          float a = k & 1 ? 1 : -1, b = k & 2 ? 1 : -1;
          V c = out(along == 'x' ? V(o.y, a * o.x, b * o.x) : along == 'y' ? V(a * o.x, o.y, b * o.x) : V(o.x, o.y, a * h.z));
          lo = vmin(lo, c);
          hi = vmax(hi, c);
        }
      return;
    }
    V h = shape == 'H' ? V(ring + this->h.x, this->h.y, ring + this->h.x) : this->h;
    for (int i = 0; i < 3; i++) {
      float a = r[i * 3] * h.x, b = r[i * 3 + 1] * h.y, c = r[i * 3 + 2] * h.z;
      e[i] = round() ? std::sqrt(a * a + b * b + c * c) : std::fabs(a) + std::fabs(b) + std::fabs(c);
    }
    lo = t - e;
    hi = t + e;
  }
  float exact(V p) const { // slower, but right for flat shapes too
    if (shape != 'E' && shape != 'S') return dist(p);
    V q = in(p);
    double e[3], y[3];
    float small = thin();
    for (int k = 0; k < 3; k++) {
      e[k] = h[k];
      y[k] = std::fabs(q[k]);
    }
    double inside = 0;
    for (int k = 0; k < 3; k++) inside += (y[k] / e[k]) * (y[k] / e[k]);
    // the closest point is e² y / (t + e²) for the t that puts it on the surface
    double low = -double(small) * small + small * y[h.x == small ? 0 : h.y == small ? 1 : 2] * 0.999999, high = 0;
    for (int k = 0; k < 3; k++) high += e[k] * e[k] * y[k] * y[k];
    high = std::sqrt(high) - double(small) * small;
    double t = inside > 1 ? max(0., low) : low;
    if (high < t) high = t;
    for (int k = 0; k < 40; k++) {
      double mid = k < 1 ? t : (low + high) / 2, g = -1;
      for (int a = 0; a < 3; a++) {
        double s = e[a] * y[a] / (mid + e[a] * e[a] + 1e-15);
        g += s * s;
      }
      if (g > 0)
        low = mid;
      else
        high = mid;
      if (high - low < 1e-7) break;
    }
    t = (low + high) / 2;
    double sum = 0;
    for (int a = 0; a < 3; a++) {
      double c = e[a] * e[a] * y[a] / (t + e[a] * e[a] + 1e-15);
      sum += (c - y[a]) * (c - y[a]);
    }
    return float(inside > 1 ? std::sqrt(sum) : -std::sqrt(sum));
  }
  float dist(V p) const { // signed distance, good near the surface
    if (shape == 'T') { // tapered capsules in a row
      float best = 1e9f;
      for (size_t k = 0; k + 1 < tube.size(); k++) {
        V a = tube[k].first, ab = tube[k + 1].first - a, ap = p - a;
        ap.y /= flat;
        ab.y /= flat;
        float r0 = tube[k].second, r1 = tube[k + 1].second, l = dot(ab, ab);
        float t = l > 1e-9f ? clamp(dot(ap, ab) / l, 0, 1) : 0;
        best = min(best, (len(ap - ab * t) - (r0 + (r1 - r0) * t)) * (flat < 1 ? flat : 1));
      }
      if (cuts[0]) best = max(best, dot(p - tube[0].first, cut[0]));
      if (cuts[1]) best = max(best, dot(p - tube.back().first, cut[1]));
      return best;
    }
    V q = in(p);
    if (!outline.empty()) {
      float x = along == 'x' ? std::sqrt(q.y * q.y + q.z * q.z) : along == 'y' ? std::sqrt(q.x * q.x + q.z * q.z) : q.x, y = along == 'x' ? q.x : q.y;
      float best = 1e18f, side = 1;
      for (size_t i = 0, j = outline.size() - 1; i < outline.size(); j = i++) {
        V a = outline[i], b = outline[j];
        float ex = b.x - a.x, ey = b.y - a.y, wx = x - a.x, wy = y - a.y;
        float k = clamp((wx * ex + wy * ey) / max(ex * ex + ey * ey, 1e-12f), 0, 1), dx = wx - ex * k, dy = wy - ey * k;
        best = min(best, dx * dx + dy * dy);
        bool c1 = y >= a.y, c2 = y < b.y, c3 = ex * wy > ey * wx;
        if ((c1 && c2 && c3) || (!c1 && !c2 && !c3)) side = -side;
      }
      float a = side * std::sqrt(best);
      if (along != 'z') return a;
      float b = std::fabs(q.z) - h.z, oa = max(a, 0.f), ob = max(b, 0.f);
      return min(max(a, b), 0.f) + std::sqrt(oa * oa + ob * ob);
    }
    if (shape == 'H') {
      float a = std::fabs(std::sqrt(q.x * q.x + q.z * q.z) - ring) - h.x, b = std::fabs(q.y) - h.y, c = thin() * 0.5f;
      a += c;
      b += c;
      return min(max(a, b), 0.f) + std::sqrt(max(a, 0.f) * max(a, 0.f) + max(b, 0.f) * max(b, 0.f)) - c;
    }
    if (round()) {
      V a = q / h;
      float k0 = len(a), k1 = len(a / h);
      return k1 < 1e-6f ? -thin() : k0 * (k0 - 1) / k1;
    }
    if (shape == 'C') {
      float a = std::sqrt(q.y * q.y + q.z * q.z) - min(h.y, h.z), b = std::fabs(q.x) - h.x;
      float oa = max(a, 0.f), ob = max(b, 0.f);
      return min(max(a, b), 0.f) + std::sqrt(oa * oa + ob * ob);
    }
    V a(std::fabs(q.x) - h.x, std::fabs(q.y) - h.y, std::fabs(q.z) - h.z);
    float box = min(max(a.x, max(a.y, a.z)), 0.f) + len(vmax(a, V()));
    if (shape == 'W') {
      V n = unit(V(0, h.z, -h.y));
      return max(box, dot(q, n));
    }
    return box;
  }
};

struct Vert {
  V p, n;
  float light = 1;
  float rim = 1; // how thick the drawn outline is here: it fades out in creases
  V lift;        // how far the point was moved from where the drawing has it
};
struct Mesh {
  vector<Vert> v;
  vector<unsigned> i;
  void add(const Mesh &o) {
    unsigned base = v.size();
    v.insert(v.end(), o.v.begin(), o.v.end());
    for (unsigned k : o.i) i.push_back(k + base);
  }
};
typedef std::function<float(V)> Field;

// ---- settings per kind of model ---------------------------------------------------------------------------------
struct Style {
  float cell, error, blend, blendCap, bevel, reach;
  bool ground;
  float floor;
};

// ---- a surface out of a distance field --------------------------------------------------------------------------
static V slope(const Field &f, V p, float e) {
  return V(f(p + V(e, 0, 0)) - f(p - V(e, 0, 0)), f(p + V(0, e, 0)) - f(p - V(0, e, 0)), f(p + V(0, 0, e)) - f(p - V(0, 0, e))) * (0.5f / e);
}
// `near` says whether a block of space may hold surface, to skip the empty ones
static Mesh surface(const Field &f, V lo, V hi, float h, const std::function<bool(V, V)> &near) {
  lo = lo - V(1, 1, 1) * (h * 2.02f);
  hi = hi + V(1, 1, 1) * (h * 2.02f);
  int n[3];
  for (;;) {
    double total = 1;
    for (int a = 0; a < 3; a++) {
      n[a] = int((hi[a] - lo[a]) / h) + 2;
      total *= n[a] + 1;
    }
    if (total < 9e6) break;
    h *= 1.12f;
  }
  int sx = n[0] + 1, sy = n[1] + 1, sz = n[2] + 1;
  vector<float> d(size_t(sx) * sy * sz, 1e9f);
  auto at = [&](int x, int y, int z) { return size_t(z) * sy * sx + size_t(y) * sx + x; };
  const int B = 8;
  for (int bz = 0; bz < sz; bz += B)
    for (int by = 0; by < sy; by += B)
      for (int bx = 0; bx < sx; bx += B) {
        V a = lo + V(bx - 1, by - 1, bz - 1) * h, b = lo + V(bx + B + 1, by + B + 1, bz + B + 1) * h;
        if (!near(a, b)) continue;
        for (int z = bz; z < min(sz, bz + B); z++)
          for (int y = by; y < min(sy, by + B); y++)
            for (int x = bx; x < min(sx, bx + B); x++) d[at(x, y, z)] = f(lo + V(x, y, z) * h);
      }
  Mesh m;
  vector<int> id(d.size(), -1);
  for (int z = 0; z < n[2]; z++)
    for (int y = 0; y < n[1]; y++)
      for (int x = 0; x < n[0]; x++) {
        float c[8];
        int in = 0;
        for (int k = 0; k < 8; k++) {
          c[k] = d[at(x + (k & 1), y + (k >> 1 & 1), z + (k >> 2))];
          in += c[k] < 0;
        }
        if (in == 0 || in == 8) continue;
        V sum;
        int count = 0;
        for (int k = 0; k < 8; k++)
          for (int a = 0; a < 3; a++) {
            int o = k | 1 << a;
            if (o == k || (c[k] < 0) == (c[o] < 0)) continue;
            float t = c[k] / (c[k] - c[o]);
            V p(k & 1, k >> 1 & 1, k >> 2);
            p[a] = t;
            sum = sum + p;
            count++;
          }
        id[at(x, y, z)] = m.v.size();
        m.v.push_back({lo + (V(x, y, z) + sum * (1.f / count)) * h, V(), 1});
      }
  auto quad = [&](int a, int b, int c, int e, bool flip) {
    if (a < 0 || b < 0 || c < 0 || e < 0) return;
    if (flip) std::swap(b, e);
    if (len(m.v[a].p - m.v[c].p) < len(m.v[b].p - m.v[e].p))
      for (int k : {a, b, c, a, c, e}) m.i.push_back(k);
    else
      for (int k : {a, b, e, b, c, e}) m.i.push_back(k);
  };
  for (int z = 1; z < n[2]; z++)
    for (int y = 1; y < n[1]; y++)
      for (int x = 1; x < n[0]; x++) {
        float c = d[at(x, y, z)];
        bool in = c < 0;
        if (in != (d[at(x + 1, y, z)] < 0)) quad(id[at(x, y - 1, z - 1)], id[at(x, y, z - 1)], id[at(x, y, z)], id[at(x, y - 1, z)], !in);
        if (in != (d[at(x, y + 1, z)] < 0)) quad(id[at(x - 1, y, z - 1)], id[at(x - 1, y, z)], id[at(x, y, z)], id[at(x, y, z - 1)], !in);
        if (in != (d[at(x, y, z + 1)] < 0)) quad(id[at(x - 1, y - 1, z)], id[at(x, y - 1, z)], id[at(x, y, z)], id[at(x - 1, y, z)], !in);
      }
  for (Vert &v : m.v) { // pull every point onto the true surface
    V g;
    for (int k = 0; k < 3; k++) {
      g = slope(f, v.p, h * 0.2f);
      float l = dot(g, g);
      if (l < 1e-8f) break;
      V step = g * (f(v.p) / l);
      float s = len(step);
      if (s > h * 0.6f) step = step * (h * 0.6f / s);
      v.p = v.p - step;
    }
    v.n = unit(slope(f, v.p, h * 0.2f));
  }
  return m;
}

static const float NORMAL = 1.2f, LIGHT = 6;
static Mesh simplify(const Mesh &m, float error, float normalWeight = NORMAL, float lightWeight = LIGHT) {
  if (m.i.size() < 36) return m;
  vector<unsigned> out(m.i.size());
  vector<float> attr;
  float extent = meshopt_simplifyScale(&m.v[0].p.x, m.v.size(), sizeof(Vert));
  float nw = normalWeight * error / extent, lw = lightWeight * error / extent;
  float weights[4] = {nw, nw, nw, lw};
  size_t count = meshopt_simplifyWithAttributes(&out[0], &m.i[0], m.i.size(), &m.v[0].p.x, m.v.size(), sizeof(Vert), &m.v[0].n.x, sizeof(Vert), weights, 4, nullptr, 0, error / extent, 0, nullptr);
  out.resize(count);
  Mesh r;
  vector<int> map(m.v.size(), -1);
  for (unsigned k : out) {
    if (map[k] < 0) {
      map[k] = r.v.size();
      r.v.push_back(m.v[k]);
    }
    r.i.push_back(map[k]);
  }
  return r;
}

// ---- single shapes ----------------------------------------------------------------------------------------------
static const Mesh &ball(int level) {
  static Mesh cache[5];
  static std::once_flag once;
  std::call_once(once, [] {
    Mesh m;
    float g = (1 + std::sqrt(5.f)) / 2;
    V p[12] = {{-1, g, 0}, {1, g, 0}, {-1, -g, 0}, {1, -g, 0}, {0, -1, g}, {0, 1, g}, {0, -1, -g}, {0, 1, -g}, {g, 0, -1}, {g, 0, 1}, {-g, 0, -1}, {-g, 0, 1}};
    int t[60] = {0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8, 3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1};
    for (V q : p) m.v.push_back({unit(q), unit(q), 1});
    for (int k : t) m.i.push_back(k);
    cache[0] = m;
    for (int l = 1; l < 5; l++) {
      Mesh s;
      s.v = m.v;
      std::map<std::pair<int, int>, int> mid;
      auto half = [&](int a, int b) {
        auto key = std::make_pair(min(a, b), max(a, b));
        auto it = mid.find(key);
        if (it != mid.end()) return it->second;
        V q = unit(m.v[a].p + m.v[b].p);
        s.v.push_back({q, q, 1});
        return mid[key] = int(s.v.size()) - 1;
      };
      for (size_t k = 0; k < m.i.size(); k += 3) {
        int a = m.i[k], b = m.i[k + 1], c = m.i[k + 2], ab = half(a, b), bc = half(b, c), ca = half(c, a);
        for (int q : {a, ab, ca, b, bc, ab, c, ca, bc, ab, bc, ca}) s.i.push_back(q);
      }
      cache[l] = m = s;
    }
  });
  return cache[level];
}
static Mesh ellipsoid(const Prim &p, float error) {
  float big = max(p.h.x, max(p.h.y, p.h.z));
  int thin = p.h.x <= p.h.y && p.h.x <= p.h.z ? 0 : p.h.y <= p.h.z ? 1 : 2;
  if (p.h[thin] < big * 0.42f) { // rings around the flat axis: the widest one is exactly the rim
    int n = int(clamp(std::sqrt(big / error) * 2.3f, 10, 40)) / 2 * 2, rings = p.h[thin] < big * 0.12f ? 3 : 4;
    int b = (thin + 1) % 3, c = (thin + 2) % 3;
    Mesh m;
    auto put = [&](float up, float t) {
      V q;
      q[thin] = std::cos(up);
      q[b] = std::sin(up) * std::cos(t);
      q[c] = std::sin(up) * std::sin(t);
      m.v.push_back({p.out(q * p.h), unit(p.turn(q / p.h)), 1});
      return int(m.v.size()) - 1;
    };
    int top = put(0, 0), bottom = put(float(M_PI), 0);
    vector<int> rows;
    for (int r = 1; r < rings * 2; r++) {
      rows.push_back(m.v.size());
      for (int k = 0; k < n; k++) put(r * float(M_PI) / 2 / rings, (k + (r & 1) * 0.5f) * float(M_PI) * 2 / n);
    }
    for (int k = 0; k < n; k++) {
      int o = (k + 1) % n;
      for (int q : {top, rows[0] + k, rows[0] + o}) m.i.push_back(q);
      for (int q : {bottom, rows.back() + o, rows.back() + k}) m.i.push_back(q);
      for (size_t r = 0; r + 1 < rows.size(); r++) {
        int a = rows[r] + k, d = rows[r] + o, e = rows[r + 1] + k, f = rows[r + 1] + o;
        if (r & 1) // the rows are turned half a step against each other
          for (int q : {a, e, d, d, e, f}) m.i.push_back(q);
        else
          for (int q : {a, f, d, a, e, f}) m.i.push_back(q);
      }
    }
    for (size_t k = 0; k < m.i.size(); k += 3) {
      Vert &x = m.v[m.i[k]], &y = m.v[m.i[k + 1]], &z = m.v[m.i[k + 2]];
      if (dot(cross(y.p - x.p, z.p - x.p), x.n + y.n + z.n) < 0) std::swap(m.i[k + 1], m.i[k + 2]);
    }
    return m;
  }
  int level = big / error > 220 ? 4 : big / error > 45 ? 3 : 2;
  Mesh m = ball(level);
  for (Vert &v : m.v) {
    V q = v.p * p.h;
    v.n = unit(p.turn(v.p / p.h));
    v.p = p.out(q);
  }
  return m;
}
// any convex solid whose corners each touch three faces, with its edges cut off by `r`
static Mesh bevelled(const vector<V> &corner, const vector<vector<int>> &faces, float r) {
  Mesh m;
  struct Corner {
    int face, vert;
  };
  vector<vector<Corner>> around(corner.size());
  std::map<std::pair<int, int>, std::pair<int, int>> edge; // (a, b) → the inset points of the face that runs a → b
  for (size_t f = 0; f < faces.size(); f++) {
    auto &loop = faces[f];
    int n = loop.size();
    V normal = unit(cross(corner[loop[1]] - corner[loop[0]], corner[loop[2]] - corner[loop[0]]));
    int base = m.v.size();
    for (int k = 0; k < n; k++) {
      V p = corner[loop[k]], a = unit(corner[loop[(k + n - 1) % n]] - p), b = unit(corner[loop[(k + 1) % n]] - p);
      float s = len(cross(a, b));
      m.v.push_back({p + (a + b) * (r / max(s, 0.2f)), normal, 1});
      around[loop[k]].push_back({int(f), base + k});
    }
    for (int k = 1; k + 1 < n; k++)
      for (int q : {base, base + k, base + k + 1}) m.i.push_back(q);
    for (int k = 0; k < n; k++) edge[{loop[k], loop[(k + 1) % n]}] = {base + k, base + (k + 1) % n};
  }
  for (auto &e : edge) {
    auto o = edge.find({e.first.second, e.first.first});
    if (e.first.first > e.first.second || o == edge.end()) continue;
    int a = e.second.first, b = e.second.second, c = o->second.first, d = o->second.second; // c sits at b's corner
    for (int q : {a, d, c, a, c, b}) m.i.push_back(q);
  }
  for (size_t c = 0; c < corner.size(); c++) {
    if (around[c].size() < 3) continue;
    int a = around[c][0].vert, b = around[c][1].vert, d = around[c][2].vert;
    V n = cross(m.v[b].p - m.v[a].p, m.v[d].p - m.v[a].p);
    if (dot(n, m.v[a].n + m.v[b].n + m.v[d].n) < 0) std::swap(b, d);
    for (int q : {a, b, d}) m.i.push_back(q);
  }
  return m;
}
static Mesh hard(const Prim &p, float bevel, float detail) {
  Mesh m;
  float r = min(bevel, p.thin() * 0.42f);
  V h = p.h;
  if (p.shape == 'B') {
    vector<V> c;
    for (int k = 0; k < 8; k++) c.push_back(V(k & 1 ? h.x : -h.x, k & 2 ? h.y : -h.y, k & 4 ? h.z : -h.z));
    m = bevelled(c, {{1, 3, 7, 5}, {0, 4, 6, 2}, {2, 6, 7, 3}, {0, 1, 5, 4}, {4, 5, 7, 6}, {0, 2, 3, 1}}, r);
  } else if (p.shape == 'W') {
    vector<V> c = {{-h.x, -h.y, -h.z}, {h.x, -h.y, -h.z}, {h.x, -h.y, h.z}, {-h.x, -h.y, h.z}, {-h.x, h.y, h.z}, {h.x, h.y, h.z}};
    m = bevelled(c, {{0, 1, 2, 3}, {3, 2, 5, 4}, {0, 4, 5, 1}, {0, 3, 4}, {1, 5, 2}}, min(r, p.thin() * 0.3f));
  } else if (p.shape == 'H') {
    int n = int(clamp(std::sqrt(p.ring / detail) * 6, 12, 32));
    float a = h.x, b = h.y, c = p.thin() * 0.5f;
    float at[8][4] = {{a, b - c, 1, 0}, {a - c, b, 0, 1}, {c - a, b, 0, 1}, {-a, b - c, -1, 0}, {-a, c - b, -1, 0}, {c - a, -b, 0, -1}, {a - c, -b, 0, -1}, {a, c - b, 1, 0}};
    for (int k = 0; k < n; k++) {
      float t = k * float(M_PI) * 2 / n, x = std::cos(t), z = std::sin(t);
      for (auto &q : at) m.v.push_back({V(x * (p.ring + q[0]), q[1], z * (p.ring + q[0])), V(x * q[2], q[3], z * q[2]), 1});
    }
    for (int k = 0; k < n; k++)
      for (int s = 0; s < 8; s++) {
        int e = k * 8, f = (k + 1) % n * 8, u = (s + 1) % 8;
        for (int q : {e + s, f + s, f + u, e + s, f + u, e + u}) m.i.push_back(q);
      }
  } else {
    float R = min(h.y, h.z);
    int n = int(clamp(std::sqrt(R / detail) * 5.5f, 6, 28));
    for (int k = 0; k < n; k++) {
      float t = k * float(M_PI) * 2 / n;
      V o(0, std::cos(t), std::sin(t));
      m.v.push_back({V(-h.x, 0, 0) + o * (R - r), V(-1, 0, 0), 1});
      m.v.push_back({V(-h.x + r, 0, 0) + o * R, o, 1});
      m.v.push_back({V(h.x - r, 0, 0) + o * R, o, 1});
      m.v.push_back({V(h.x, 0, 0) + o * (R - r), V(1, 0, 0), 1});
    }
    for (int k = 0; k < n; k++) {
      int a = k * 4, b = (k + 1) % n * 4;
      for (int s = 0; s < 3; s++)
        for (int q : {a + s, a + s + 1, b + s + 1, a + s, b + s + 1, b + s}) m.i.push_back(q);
      if (k > 0 && k + 1 < n) {
        for (int q : {0, a, b}) m.i.push_back(q);
        for (int q : {3, b + 3, a + 3}) m.i.push_back(q);
      }
    }
  }
  // outward-facing triangles, whatever the shape did
  for (size_t k = 0; k < m.i.size(); k += 3) {
    Vert &a = m.v[m.i[k]], &b = m.v[m.i[k + 1]], &c = m.v[m.i[k + 2]];
    if (dot(cross(b.p - a.p, c.p - a.p), a.n + b.n + c.n) < 0) std::swap(m.i[k + 1], m.i[k + 2]);
  }
  for (Vert &v : m.v) {
    v.n = p.turn(v.n);
    v.p = p.out(v.p);
  }
  return m;
}

// evens out grainy shadows
static void soften(Mesh &m, int rounds) {
  vector<float> sum(m.v.size()), count(m.v.size());
  for (int k = 0; k < rounds; k++) {
    std::fill(sum.begin(), sum.end(), 0.f);
    std::fill(count.begin(), count.end(), 0.f);
    for (size_t t = 0; t < m.i.size(); t += 3)
      for (int c = 0; c < 3; c++) {
        unsigned a = m.i[t + c], b = m.i[t + (c + 1) % 3], d = m.i[t + (c + 2) % 3];
        sum[a] += m.v[b].light + m.v[d].light;
        count[a] += 2;
      }
    for (size_t q = 0; q < m.v.size(); q++)
      if (count[q] > 0) m.v[q].light = m.v[q].light * 0.4f + sum[q] / count[q] * 0.6f;
  }
}

// ---- soft shadows -----------------------------------------------------------------------------------------------
struct Shade {
  V lo;
  float h = 0, reach = 1;
  int n[3] = {0, 0, 0};
  vector<float> d;
  bool ground = false;
  float floor = 0;
  void build(const vector<const Prim *> &prims, V a, V b, float cell, float far) {
    h = cell;
    reach = far;
    lo = a - V(1, 1, 1) * (h * 2);
    for (;;) {
      double total = 1;
      for (int k = 0; k < 3; k++) {
        n[k] = int((b[k] - lo[k]) / h) + 4;
        total *= n[k];
      }
      if (total < 4e6) break;
      h *= 1.15f;
      lo = a - V(1, 1, 1) * (h * 2);
    }
    d.assign(size_t(n[0]) * n[1] * n[2], far);
    for (const Prim *p : prims) {
      int from[3], to[3];
      for (int k = 0; k < 3; k++) {
        from[k] = max(0, int((p->lo[k] - far * 0.6f - lo[k]) / h));
        to[k] = min(n[k] - 1, int((p->hi[k] + far * 0.6f - lo[k]) / h) + 1);
      }
      for (int z = from[2]; z <= to[2]; z++)
        for (int y = from[1]; y <= to[1]; y++)
          for (int x = from[0]; x <= to[0]; x++) {
            float &q = d[(size_t(z) * n[1] + y) * n[0] + x];
            q = min(q, p->dist(lo + V(x, y, z) * h));
          }
    }
  }
  float at(V p) const {
    float g = ground ? p.y - floor : 1e9f;
    V q = (p - lo) * (1 / h);
    int x = int(std::floor(q.x)), y = int(std::floor(q.y)), z = int(std::floor(q.z));
    if (x < 0 || y < 0 || z < 0 || x >= n[0] - 1 || y >= n[1] - 1 || z >= n[2] - 1) return min(reach * 0.5f, g);
    float fx = q.x - x, fy = q.y - y, fz = q.z - z;
    const float *a = &d[(size_t(z) * n[1] + y) * n[0] + x];
    const float *b = a + n[0], *c = a + size_t(n[0]) * n[1], *e = c + n[0];
    float v0 = (a[0] * (1 - fx) + a[1] * fx) * (1 - fy) + (b[0] * (1 - fx) + b[1] * fx) * fy;
    float v1 = (c[0] * (1 - fx) + c[1] * fx) * (1 - fy) + (e[0] * (1 - fx) + e[1] * fx) * fy;
    return min(v0 * (1 - fz) + v1 * fz, g);
  }
  // how much sky a point sees: 1 is open
  float light(V p, V nrm) const {
    static vector<V> dirs;
    static std::once_flag once;
    std::call_once(once, [] {
      const int N = 120;
      for (int k = 0; k < N; k++) {
        float y = 1 - 2 * (k + 0.5f) / N, r = std::sqrt(1 - y * y), t = k * 2.399963f;
        dirs.push_back(V(std::cos(t) * r, y, std::sin(t) * r));
      }
    });
    V s = p + nrm * (h * 1.1f);
    float seen = 0, total = 0;
    for (V w : dirs) {
      float c = dot(nrm, w);
      if (c <= 0.02f) continue;
      total += c * 0.93f;
      c *= 0.8f + 0.2f * w.y;
      float t = h * 0.4f, open = 1;
      for (int k = 0; k < 16 && t < reach; k++) {
        float q = at(s + w * t);
        if (q < h * 0.12f) {
          open = clamp(t / reach, 0, 1);
          open = open * open * (3 - 2 * open);
          break;
        }
        t += max(q, h * 0.5f);
      }
      seen += c * open;
    }
    return total > 0 ? min(1.f, seen / total) : 1;
  }
};

// ---- a whole model ----------------------------------------------------------------------------------------------
static bool isFace(const string &tag) { return tag == "Eye" || tag == "Glint" || tag == "Mouth" || tag == "Cheek" || tag == "Lid" || tag == "Fang" || tag == "Iris" || tag == "Tongue"; }
static float bulk(const Prim &p) { return p.h.x * p.h.y * p.h.z; }
static bool within(V p, V lo, V hi, float gap) { return p.x > lo.x - gap && p.y > lo.y - gap && p.z > lo.z - gap && p.x < hi.x + gap && p.y < hi.y + gap && p.z < hi.z + gap; }
static bool overlap(V alo, V ahi, V blo, V bhi, float gap) { return alo.x < bhi.x + gap && blo.x < ahi.x + gap && alo.y < bhi.y + gap && blo.y < ahi.y + gap && alo.z < bhi.z + gap && blo.z < ahi.z + gap; }

struct Piece { // one shape, or round shapes of one colour that melt together
  vector<const Prim *> mine;
  vector<float> k;
  float thin = 1e9f, widest = 0, bulk = 0;
  V lo = V(1e9, 1e9, 1e9), hi = V(-1e9, -1e9, -1e9);
  int group = 0;
  float error = 0; // how far the finished surface may be off
  Mesh whole; // its surface before anything is cut away, where the finished model has it
  void close(const Style &s) {
    std::sort(mine.begin(), mine.end(), [](const Prim *a, const Prim *b) {
      float x = ::bulk(*a), y = ::bulk(*b);
      return x != y ? x > y : a->index < b->index;
    });
    bulk = ::bulk(*mine[0]);
    for (auto p : mine) {
      k.push_back(min(p->thin() * s.blend, s.blendCap));
      if (mine.size() > 1) widest = max(widest, k.back());
      thin = min(thin, p->thin());
      lo = vmin(lo, p->lo);
      hi = vmax(hi, p->hi);
    }
  }
  bool soft() const { return mine[0]->round(); }
  // the surface as drawn (0) and as melted (1)
  float at(V p, bool melted = true) const {
    if (mine.size() == 1) return mine[0]->exact(p);
    float d = 1e9f;
    for (size_t a = 0; a < mine.size(); a++) {
      const Prim &q = *mine[a];
      if (d < 1e8f && !within(p, q.lo, q.hi, k[a] + widest)) continue;
      float e = q.dist(p);
      if (d > 1e8f) {
        d = e;
        continue;
      }
      float w = melted ? max(k[a] - std::fabs(d - e), 0.f) : 0;
      d = min(d, e) - w * w / (4 * k[a]);
    }
    return d;
  }
  void cast(const Style &s) {
    if (!soft())
      whole = hard(*mine[0], s.bevel, s.cell * 2.6f);
    else if (mine.size() == 1 && mine[0]->shape != 'T')
      whole = ellipsoid(*mine[0], error * 0.6f);
    else
      whole = surface([&](V p) { return at(p); }, lo, hi, clamp(thin / 2.4f, s.cell * 0.7f, s.cell * 3), [&](V a, V b) {
        for (auto p : mine)
          if (overlap(a, b, p->lo, p->hi, widest)) return true;
        return false;
      });
  }
};
struct Group {
  const Prim *first;
  vector<const Prim *> prims, marks; // marks lie on something bigger like paint
  Mesh mesh;
  V center, size;
  string blob;
};
struct Model {
  string key, kind, text;
  vector<Prim> prims;
  vector<Group> groups;
  vector<Piece> pieces;
};
static bool pokes(const Prim &a, const Prim &b, float gap) { // for shapes whose middle is not inside them
  if (a.shape == 'T')
    for (auto &q : a.tube)
      if (b.dist(q.first) < q.second + gap) return true;
  if (a.shape == 'H')
    for (int k = 0; k < 24; k++) {
      float t = k * float(M_PI) / 12;
      if (b.dist(a.out(V(std::cos(t) * a.ring, 0, std::sin(t) * a.ring))) < a.thin() + gap) return true;
    }
  return false;
}
static bool meets(const Prim &a, const Prim &b, float gap) {
  if (!overlap(a.lo, a.hi, b.lo, b.hi, gap)) return false;
  if (a.shape == 'T' || a.shape == 'H' || b.shape == 'T' || b.shape == 'H') return pokes(a, b, gap) || pokes(b, a, gap);
  for (int k = 0; k <= 16; k++) {
    V p = a.t + (b.t - a.t) * (k / 16.f);
    if (a.dist(p) < gap && b.dist(p) < gap) return true;
  }
  return false;
}
static void gather(Model &m, int group, const Style &s) { // which round shapes belong together
  vector<const Prim *> soft;
  auto alone = [&](const Prim *p) {
    m.pieces.push_back({});
    m.pieces.back().group = group;
    m.pieces.back().mine.push_back(p);
    m.pieces.back().close(s);
  };
  for (auto p : m.groups[group].prims)
    if (p->round() && !isFace(p->tag) && !p->cuts[0] && !p->cuts[1] && (p->shape == 'T' || (p->thin() >= s.cell * 1.7f && p->thin() > 0.11f * max(p->h.x, max(p->h.y, p->h.z)))))
      soft.push_back(p);
    else
      alone(p);
  vector<char> done(soft.size());
  for (size_t a = 0; a < soft.size(); a++) {
    if (done[a]) continue;
    Piece body;
    body.group = group;
    vector<size_t> todo = {a};
    done[a] = 1;
    while (!todo.empty()) {
      size_t q = todo.back();
      todo.pop_back();
      body.mine.push_back(soft[q]);
      for (size_t b = 0; b < soft.size(); b++)
        if (!done[b] && meets(*soft[q], *soft[b], min(soft[q]->thin(), soft[b]->thin()) * 0.25f)) {
          done[b] = 1;
          todo.push_back(b);
        }
    }
    body.close(s);
    m.pieces.push_back(body);
  }
}

struct Skin { // the surface of everything bigger
  static constexpr float NEAR = 0.3f;
  vector<const Piece *> pieces;
  float at(V p, bool melted = true) const {
    float d = 1e9f;
    for (auto q : pieces)
      if (within(p, q->lo, q->hi, NEAR + q->widest)) d = min(d, q->at(p, melted));
    return d;
  }
  float hair(V p) const { // how far above the drawn surface something has to lie to stay on top
    float d = 1e9f, e = 0;
    for (auto q : pieces)
      if (within(p, q->lo, q->hi, NEAR + q->widest)) {
        float now = q->at(p);
        if (now < d) {
          d = now;
          e = q->error;
        }
      }
    return e * 1.5f + 0.005f;
  }
  V up(V p) const {
    return unit(slope([&](V q) { return min(at(q), 1.f); }, p, 0.01f));
  }
  V swell(V p) const { // how far melting moved the surface here
    float now = at(p);
    if (now > NEAR) return V();
    float by = at(p, false) - now;
    return by < 0.002f ? V() : up(p) * by;
  }
};

// keeps the part of a mesh where `f` is not negative; `up` holds f at every point
static void clip(Mesh &m, vector<float> &up, const std::function<float(const Vert &)> &f) {
  std::map<std::pair<unsigned, unsigned>, unsigned> cuts;
  auto cut = [&](unsigned a, unsigned b) {
    auto key = std::make_pair(min(a, b), max(a, b));
    auto it = cuts.find(key);
    if (it != cuts.end()) return it->second;
    if (up[a] < up[b]) std::swap(a, b);
    float lo = 0, hi = 1; // a is above, b below
    Vert v;
    for (int k = 0; k < 7; k++) {
      float t = k == 0 ? up[a] / (up[a] - up[b]) : (lo + hi) / 2;
      v.p = m.v[a].p + (m.v[b].p - m.v[a].p) * t;
      v.n = unit(m.v[a].n + (m.v[b].n - m.v[a].n) * t);
      v.lift = m.v[a].lift + (m.v[b].lift - m.v[a].lift) * t;
      (f(v) > 0 ? lo : hi) = t;
    }
    m.v.push_back(v);
    up.push_back(0);
    return cuts[key] = unsigned(m.v.size()) - 1;
  };
  vector<unsigned> keep;
  for (size_t k = 0; k < m.i.size(); k += 3) {
    unsigned t[3] = {m.i[k], m.i[k + 1], m.i[k + 2]};
    int in = (up[t[0]] >= 0) + (up[t[1]] >= 0) + (up[t[2]] >= 0);
    if (in == 3)
      keep.insert(keep.end(), t, t + 3);
    else if (in > 0) {
      int s = 0;
      while (in == 1 ? up[t[s]] < 0 : up[t[s]] >= 0) s++;
      unsigned a = t[s], b = t[(s + 1) % 3], c = t[(s + 2) % 3];
      if (in == 1) {
        unsigned x = cut(a, b), y = cut(a, c);
        keep.insert(keep.end(), {a, x, y});
      } else {
        unsigned x = cut(b, a), y = cut(c, a);
        keep.insert(keep.end(), {x, b, c, x, c, y});
      }
    }
  }
  m.i = keep;
}
// Two colours that meet at a flat angle would tear into teeth. So the smaller one is cut along a clean line where it
// meets the bigger one and lies a hair above it. At steep angles it keeps going a little way in.
static Mesh trim(Mesh &whole, const Skin &skin) {
  Mesh m = whole;
  if (skin.pieces.empty() || m.i.empty()) return m;
  auto height = [&](const Vert &v, V &raise) {
    raise = V();
    float d = skin.at(v.p), hair = skin.hair(v.p);
    if (d > hair * 6) return hair * 5;
    V g = skin.up(v.p);
    float flat = clamp((dot(g, v.n) - 0.5f) / 0.35f, 0, 1);
    raise = g * (hair * flat * clamp(1.4f - d / (hair * 2.5f), 0, 1));
    return d + hair * 3 * (1 - flat);
  };
  V raise;
  vector<float> up(m.v.size());
  bool any = false;
  for (size_t k = 0; k < m.v.size(); k++) any |= (up[k] = height(m.v[k], raise)) < 0;
  if (any) clip(m, up, [&](const Vert &v) { return height(v, raise); });
  for (Mesh *one : {&m, &whole})
    for (Vert &v : one->v) {
      height(v, raise);
      v.p = v.p + raise;
      v.lift = v.lift + raise;
    }
  return m;
}
// hard bits such as buttons, badges and mouths move out as a whole
static Prim settle(Prim p, const Skin &skin) {
  float size = max(p.hi.x - p.lo.x, max(p.hi.y - p.lo.y, p.hi.z - p.lo.z));
  if (size > 1.4f || std::fabs(skin.at(p.t, false)) > p.thin() + 0.05f) return p;
  p.t = p.t + skin.swell(p.t);
  p.bounds();
  return p;
}
// a shape that hardly rises above bigger things is a marking on them
static bool marking(const Prim &p, const vector<const Prim *> &bigger, float most) {
  if ((p.shape != 'E' && p.shape != 'S' && p.shape != 'C') || bigger.empty()) return false;
  vector<const Prim *> close;
  for (auto q : bigger)
    if (overlap(p.lo, p.hi, q->lo, q->hi, most)) close.push_back(q);
  if (close.empty()) return false;
  Mesh m = p.round() ? ellipsoid(p, 0.02f) : hard(p, 0.01f, 0.05f);
  for (Vert &v : m.v) {
    float d = 1e9f;
    for (auto q : close) d = min(d, q->exact(v.p));
    if (d > most) return false;
  }
  return true;
}
// a marking is cut out of the skin it lies on
static Mesh paint(const Prim &mark, const Skin &skin, const vector<const Prim *> &under, float fine) {
  Mesh out;
  fine = min(fine, mark.thin() * 0.9f + 0.012f);
  V bite = mark.turn(mark.bite);
  float bold = isFace(mark.tag) ? 0 : 0.022f; // a touch bigger, so that belts and bands never break up
  const Piece *piece = nullptr;
  auto swell = [&](V p) { return piece->mine.size() == 1 ? 0 : max(piece->at(p, false) - piece->at(p), 0.f); };
  auto origin = [&](const Vert &v) { // the same point in the drawing
    V p = v.p - v.lift;
    float by = swell(p);
    return by < 0.002f ? p : p - unit(slope([&](V q) { return piece->at(q); }, p, 0.01f)) * by;
  };
  auto depth = [&](const Vert &v) {
    if (!isFace(mark.tag)) return bold + swell(v.p - v.lift) - mark.exact(v.p - v.lift); // smooth, even where things melt
    V p = origin(v);
    float d = -mark.exact(p);
    return mark.bitten ? min(d, mark.exact(p - bite)) : d;
  };
  auto edge = [](const Mesh &m, size_t k) {
    V a = m.v[m.i[k]].p, b = m.v[m.i[k + 1]].p, c = m.v[m.i[k + 2]].p;
    return max(len(a - b), max(len(b - c), len(c - a)));
  };
  for (auto one : skin.pieces) {
    piece = one;
    if (!overlap(mark.lo, mark.hi, piece->lo, piece->hi, piece->widest)) continue;
    const Mesh &w = piece->whole;
    float hair = piece->error * 1.5f + 0.005f;
    Mesh m;
    vector<float> up;
    vector<int> id(w.v.size(), -1);
    for (size_t k = 0; k < w.i.size(); k += 3) {
      V a = w.v[w.i[k]].p, b = w.v[w.i[k + 1]].p, c = w.v[w.i[k + 2]].p;
      if (!overlap(vmin(a, vmin(b, c)), vmax(a, vmax(b, c)), mark.lo, mark.hi, 0.15f)) continue;
      for (int q = 0; q < 3; q++) {
        int &t = id[w.i[k + q]];
        if (t < 0) {
          t = m.v.size();
          m.v.push_back(w.v[w.i[k + q]]);
          up.push_back(depth(m.v.back()));
        }
        m.i.push_back(t);
      }
    }
    for (int round = 0; round < 7; round++) { // smaller and smaller triangles around the marking
      Mesh n;
      n.v = m.v;
      float longest = 0;
      std::map<std::pair<int, int>, int> mid;
      auto half = [&](int a, int b) {
        auto it = mid.emplace(std::make_pair(min(a, b), max(a, b)), int(n.v.size()));
        if (!it.second) return it.first->second;
        Vert v;
        v.lift = (m.v[a].lift + m.v[b].lift) * 0.5f;
        v.p = (m.v[a].p + m.v[b].p) * 0.5f - v.lift;
        v.n = unit(m.v[a].n + m.v[b].n);
        if (piece->soft())
          for (int k = 0; k < 2; k++) {
            V g = slope([&](V p) { return piece->at(p); }, v.p, 0.006f);
            v.p = v.p - g * (piece->at(v.p) / max(dot(g, g), 0.05f));
            v.n = unit(g);
          }
        v.p = v.p + v.lift;
        n.v.push_back(v);
        up.push_back(depth(v));
        return it.first->second;
      };
      for (size_t k = 0; k < m.i.size(); k += 3) {
        int a = m.i[k], b = m.i[k + 1], c = m.i[k + 2];
        float e = edge(m, k);
        if (max(up[a], max(up[b], up[c])) < -e) continue;
        longest = max(longest, e);
        if (e <= fine) {
          for (int q : {a, b, c}) n.i.push_back(q);
          continue;
        }
        int ab = half(a, b), bc = half(b, c), ca = half(c, a);
        for (int q : {a, ab, ca, b, bc, ab, c, ca, bc, ab, bc, ca}) n.i.push_back(q);
      }
      m = n;
      if (longest <= fine) break;
    }
    clip(m, up, depth);
    vector<char> shown(m.v.size());
    for (size_t k = 0; k < m.v.size(); k++) shown[k] = skin.at(m.v[k].p) > -hair;
    vector<unsigned> keep;
    for (size_t k = 0; k < m.i.size(); k += 3)
      if (shown[m.i[k]] || shown[m.i[k + 1]] || shown[m.i[k + 2]])
        for (int q = 0; q < 3; q++) keep.push_back(m.i[k + q]);
    m.i = keep;
    for (Vert &v : m.v) {
      int layer = 0;
      V p = origin(v);
      for (auto u : under)
        if (within(p, u->lo, u->hi, 0.1f) && u->exact(p) < 0.02f) layer++;
      v.p = v.p + v.n * (hair + max(hair * 0.5f, 0.009f) * layer);
      v.rim = 0;
    }
    out.add(m);
  }
  return out;
}
// The outline is the model a little larger, seen from inside. Where that would poke into a neighbour it fades out.
static void rims(Mesh &m, const vector<const Prim *> &own, const vector<const Prim *> &others, float width) {
  auto room = [](V p, const vector<const Prim *> &prims, float reach) {
    float d = reach;
    for (auto q : prims)
      if (within(p, q->lo, q->hi, reach)) d = min(d, q->exact(p));
    return d / reach;
  };
  for (Vert &v : m.v) {
    if (v.rim == 0) continue;
    float far = width * 3.5f;
    float open = min((room(v.p + v.n * width, others, width) - 0.3f) / 0.6f, (room(v.p + v.n * far, own, far) - 0.35f) / 0.45f);
    v.rim = std::round(clamp(open, 0, 1) * 7) / 7;
  }
  for (int round = 0; round < 4; round++) // no triangle of the outline may turn over: it would show as a stray dash
    for (size_t k = 0; k < m.i.size(); k += 3) {
      Vert *t[3] = {&m.v[m.i[k]], &m.v[m.i[k + 1]], &m.v[m.i[k + 2]]};
      V p[3], n;
      for (int c = 0; c < 3; c++) {
        p[c] = t[c]->p + t[c]->n * (width * t[c]->rim);
        n = n + t[c]->n;
      }
      V now = cross(p[1] - p[0], p[2] - p[0]);
      if (dot(now, unit(n)) < 0.35f * len(now))
        for (Vert *v : t) v->rim = std::floor(v->rim * 3.5f) / 7;
    }
}

// drops triangles buried in other shapes
static void bury(Mesh &m, const vector<const Prim *> &cover, float depth) {
  if (cover.empty()) return;
  vector<char> hidden(m.v.size());
  auto deep = [&](V p) {
    for (auto c : cover)
      if (within(p, c->lo, c->hi, 0) && c->dist(p) < -depth) return true;
    return false;
  };
  for (size_t k = 0; k < m.v.size(); k++) hidden[k] = deep(m.v[k].p);
  vector<unsigned> keep;
  for (size_t k = 0; k < m.i.size(); k += 3) {
    unsigned a = m.i[k], b = m.i[k + 1], c = m.i[k + 2];
    if (hidden[a] && hidden[b] && hidden[c] && deep((m.v[a].p + m.v[b].p + m.v[c].p) * (1 / 3.f))) continue;
    keep.insert(keep.end(), {a, b, c});
  }
  m.i = keep;
}

static void put16(string &s, int v) {
  s += char(v & 255);
  s += char(v >> 8 & 255);
}
static void pack(Group &g) {
  Mesh &m = g.mesh;
  if (m.i.empty()) return;
  vector<unsigned> idx(m.i.size());
  meshopt_optimizeVertexCache(&idx[0], &m.i[0], m.i.size(), m.v.size());
  vector<unsigned> remap(m.v.size());
  size_t nv = meshopt_optimizeVertexFetchRemap(&remap[0], &idx[0], idx.size(), m.v.size());
  vector<Vert> v(nv);
  for (size_t k = 0; k < m.v.size(); k++)
    if (remap[k] != ~0u) v[remap[k]] = m.v[k];
  for (unsigned &k : idx) k = remap[k];
  V lo(1e9, 1e9, 1e9), hi(-1e9, -1e9, -1e9);
  for (Vert &q : v) {
    lo = vmin(lo, q.p);
    hi = vmax(hi, q.p);
  }
  g.center = (lo + hi) * 0.5f;
  g.size = vmax(hi - lo, V(0.001f, 0.001f, 0.001f));
  const int Q = 1023; // 10 bits an axis
  string lows, highs, normals, lights;
  for (int a = 0; a < 3; a++) {
    int last = 0;
    for (Vert &q : v) {
      int c = int(std::lround((q.p[a] - lo[a]) / g.size[a] * Q)), d = c - last;
      last = c;
      unsigned z = d < 0 ? unsigned(-d) * 2 - 1 : unsigned(d) * 2; // small steps make small numbers
      lows += char(z & 255);
      highs += char(z >> 8);
    }
  }
  int lu = 0, lv = 0, ll = 0;
  string nu, nw, rim;
  for (Vert &q : v) {
    V n = q.n;
    float s = std::fabs(n.x) + std::fabs(n.y) + std::fabs(n.z);
    float x = n.x / s, z = n.z / s;
    if (n.y < 0) {
      float ox = (1 - std::fabs(z)) * (x >= 0 ? 1 : -1), oz = (1 - std::fabs(x)) * (z >= 0 ? 1 : -1);
      x = ox;
      z = oz;
    }
    int a = int(std::lround((x * 0.5f + 0.5f) * 126)), b = int(std::lround((z * 0.5f + 0.5f) * 126)), c = int(std::lround(clamp(q.light, 0, 1) * 63));
    nu += char(a - lu);
    nw += char(b - lv);
    lights += char(c - ll);
    rim += char(std::lround(q.rim * 7));
    lu = a;
    lv = b;
    ll = c;
  }
  string tris;
  int high = 0;
  for (unsigned k : idx) { // steps back from the newest point: mostly tiny
    int c = high - int(k);
    if (c == 0) high++;
    if (c < 255)
      tris += char(c);
    else {
      tris += char(255);
      put16(tris, c);
    }
  }
  string &o = g.blob;
  o.clear();
  put16(o, nv);
  put16(o, idx.size() / 3);
  put16(o, tris.size() & 65535);
  put16(o, tris.size() >> 16);
  o += lows + highs + nu + nw + lights + rim + tris;
}

static void attach(Model &m) { // bits that only touch a limb move with it
  for (int round = 0; round < 3; round++)
    for (Prim &p : m.prims) {
      if (p.limb != "-" || isFace(p.tag) || p.index == 0) continue;
      const Prim *limb = nullptr;
      bool held = false;
      for (Prim &q : m.prims) {
        if (&q == &p || isFace(q.tag) || !meets(p, q, 0.03f)) continue;
        if (q.limb != "-")
          limb = &q;
        else if (bulk(q) > bulk(p) * 0.5f)
          held = true;
      }
      if (limb && !held) p.limb = limb->limb;
    }
}

static std::atomic<size_t> spent[6]; // triangles by kind of shape: round, block, cylinder, wedge, hoop, marking
static void sculpt(Model &m) {
  bool pet = m.kind == "pet";
  if (pet) attach(m);
  V lo(1e9, 1e9, 1e9), hi(-1e9, -1e9, -1e9);
  for (Prim &p : m.prims) {
    lo = vmin(lo, p.lo);
    hi = vmax(hi, p.hi);
  }
  Style s;
  float size = max(hi.x - lo.x, max(hi.y - lo.y, hi.z - lo.z));
  if (pet) {
    s = {0.034f, clamp(0.004f * size, 0.01f, 0.022f), 0.95f, 0.55f, 0.085f, 1.5f, true, -1};
  } else {
    float u = clamp(size / 14, 0.4f, 4);
    s = {0.05f * u, 0.012f * u, 0.8f, 1.2f * u, 0.14f * std::sqrt(u), 2.4f * u, true, max(lo.y, -0.6f)};
  }
  // shapes of one colour, material and limb end up in one mesh
  std::map<string, int> known;
  vector<int> group(m.prims.size());
  vector<int> order(m.prims.size());
  for (Prim &p : m.prims) {
    char key[160];
    snprintf(key, sizeof key, "%s|%s|%s|%d,%d,%d|%.2f|%.2f", p.limb.c_str(), isFace(p.tag) ? p.tag.c_str() : "", p.material.c_str(), p.rgb[0], p.rgb[1], p.rgb[2], p.clear, p.refl);
    auto it = known.find(key);
    if (it == known.end()) {
      it = known.emplace(key, int(m.groups.size())).first;
      m.groups.push_back({});
      m.groups.back().first = &p;
    }
    group[p.index] = it->second;
    order[p.index] = p.index;
  }
  // from big to small: what is a thing, and what a marking on a bigger thing?
  std::sort(order.begin(), order.end(), [&](int a, int b) {
    float x = bulk(m.prims[a]), y = bulk(m.prims[b]);
    return x != y ? x > y : a < b;
  });
  auto below = [&](const Prim &a, const Prim &b) { // can `a` lie on `b`?
    return group[a.index] != group[b.index] && b.clear < (a.clear < 0.05f ? 0.28f : 0.05f) && a.limb == b.limb && (!isFace(b.tag) || isFace(a.tag));
  };
  vector<const Prim *> things, marks, solid;
  for (int k : order) {
    const Prim &p = m.prims[k];
    vector<const Prim *> bigger;
    for (auto q : things)
      if (below(p, *q)) bigger.push_back(q);
    bool mark = p.painted || p.tag == "Tongue" || marking(p, bigger, isFace(p.tag) ? 0.04f : pet ? 0.11f : 0.08f * s.cell / 0.05f);
    (mark ? marks : things).push_back(&p);
    (mark ? m.groups[group[k]].marks : m.groups[group[k]].prims).push_back(&p);
    if (p.clear < 0.05f && !isFace(p.tag) && !mark) solid.push_back(&p);
  }
  for (size_t g = 0; g < m.groups.size(); g++) gather(m, g, s);
  for (Piece &p : m.pieces) {
    p.error = p.soft() ? min(isFace(p.mine[0]->tag) ? 0.006f : s.error, p.thin * 0.22f) : 0.002f;
    p.cast(s);
  }
  Shade shade;
  shade.build(solid, lo, hi, clamp(size / 90, 0.03f, 1), s.reach);
  shade.ground = s.ground;
  shade.floor = s.floor;
  auto finish = [&](Mesh &one, const Prim &p, float error) {
    if (!isFace(p.tag) && p.material != "Neon") {
      for (Vert &v : one.v) v.light = shade.light(v.p, v.n);
      if (error > 0) soften(one, 3);
      if (pet) // light on top, deeper and richer towards the feet
        for (Vert &v : one.v) v.light *= 0.76f + 0.24f * clamp((v.p.y + 1) / min(2.2f, (hi.y + 1) * 0.75f), 0, 1);
    } else if (p.tag == "Iris") { // dark under the lid, bright below
      float a = 1e9f, b = -1e9f;
      for (Vert &v : one.v) a = min(a, v.p.y), b = max(b, v.p.y);
      for (Vert &v : one.v) v.light = 1 - 0.6f * clamp((v.p.y - a) / max(b - a, 1e-3f) * 1.5f - 0.5f, 0, 1);
    }
    if (error > 0) one = simplify(one, error);
    m.groups[group[p.index]].mesh.add(one);
  };
  std::stable_sort(m.pieces.begin(), m.pieces.end(), [](const Piece &a, const Piece &b) { return a.bulk > b.bulk; });
  for (Piece &piece : m.pieces) {
    const Prim &p = *piece.mine[0];
    bool face = isFace(p.tag);
    vector<const Prim *> cover; // what other colours cover can go, unless a moving limb is involved
    Skin skin;
    for (Piece &q : m.pieces)
      if (below(p, *q.mine[0])) {
        if (q.bulk > piece.bulk) skin.pieces.push_back(&q);
        cover.insert(cover.end(), q.mine.begin(), q.mine.end());
      }
    V span = piece.hi - piece.lo, middle = (piece.lo + piece.hi) * 0.5f;
    bool stud = pet && max(span.x, max(span.y, span.z)) < 0.45f && skin.at(middle, false) < piece.thin * 1.2f;
    if (!piece.soft()) {
      Prim moved = settle(p, skin);
      piece.whole = hard(moved, s.bevel, s.cell * 2.6f);
      for (Vert &v : piece.whole.v) {
        v.lift = moved.t - p.t;
        if (stud) v.rim = 0;
      }
      Mesh one = piece.whole;
      if (!face) bury(one, cover, s.cell * 0.8f);
      finish(one, p, 0);
      spent[p.shape == 'B' ? 1 : p.shape == 'C' ? 2 : p.shape == 'W' ? 3 : 4] += one.i.size() / 3;
      continue;
    }
    for (Vert &v : piece.whole.v) {
      v.lift = skin.swell(v.p);
      v.p = v.p + v.lift;
      if (stud) v.rim = 0;
    }
    Mesh one = trim(piece.whole, skin);
    if (!face) bury(one, cover, s.cell * 0.8f);
    finish(one, p, piece.error);
    spent[0] += one.i.size() / 3;
  }
  for (size_t k = 0; k < marks.size(); k++) {
    const Prim &p = *marks[k];
    Skin skin;
    vector<const Prim *> under;
    bool free = p.painted && !isFace(p.tag); // veins and spots go over everything, their own colour too
    for (Piece &q : m.pieces)
      if (q.bulk > bulk(p) && (below(p, *q.mine[0]) || (free && q.mine[0]->limb == p.limb && q.mine[0]->clear < 0.28f && !isFace(q.mine[0]->tag)))) skin.pieces.push_back(&q);
    for (size_t q = 0; q < k; q++)
      if (below(p, *marks[q])) under.push_back(marks[q]);
    Mesh one = paint(p, skin, under, s.cell * 1.5f);
    finish(one, p, min(isFace(p.tag) ? 0.003f : s.error * 0.45f, p.thin() * 0.3f));
    spent[5] += one.i.size() / 3;
  }
  for (Group &g : m.groups) {
    if (pet && !isFace(g.first->tag)) {
      vector<const Prim *> own, others;
      for (auto p : things)
        if (p->clear < 0.05f && !isFace(p->tag)) (group[p->index] == group[g.first->index] ? own : others).push_back(p);
      rims(g.mesh, own, others, 0.045f);
    }
    pack(g);
  }
  m.pieces.clear();
  m.pieces.shrink_to_fit();
}

static uint64_t hash(const string &s, uint64_t h = 1469598103934665603ull) {
  for (unsigned char c : s) h = (h ^ c) * 1099511628211ull;
  return h;
}
static string line(const Model &m, const Group &g, uint64_t id) {
  char buf[400];
  const Prim &p = *g.first;
  int nv = (unsigned char)g.blob[0] | (unsigned char)g.blob[1] << 8, nt = (unsigned char)g.blob[2] | (unsigned char)g.blob[3] << 8;
  snprintf(buf, sizeof buf, "G %016llx %d %s %s %d %d %.5f %.5f %.5f %.5f %.5f %.5f\n", (unsigned long long)id, p.index, p.tag.c_str(), p.limb.c_str(), nv, nt, g.center.x, g.center.y, g.center.z, g.size.x, g.size.y, g.size.z);
  return buf;
}

#ifndef SCULPT_LIB // scenery.cpp borrows everything above
int main(int argc, char **argv) {
  if (argc < 3) return puts("sculpt recipes.txt out-folder [cache-folder]"), 1;
  std::ifstream in(argv[1]);
  string out = argv[2], cache = argc > 3 ? argv[3] : "", row;
  vector<Model> models;
  while (std::getline(in, row)) {
    std::istringstream s(row);
    char type;
    if (!(s >> type)) continue;
    if (type == 'M') {
      models.emplace_back();
      s >> models.back().key >> models.back().kind;
      models.back().text = models.back().kind + "\n";
    } else if (type == 'P') {
      Model &m = models.back();
      Prim p;
      V z;
      s >> p.shape >> z.x >> z.y >> z.z >> p.t.x >> p.t.y >> p.t.z;
      for (float &r : p.r) s >> r;
      string form;
      s >> p.rgb[0] >> p.rgb[1] >> p.rgb[2] >> p.material >> p.clear >> p.refl >> p.tag >> p.limb >> form;
      if (p.shape == 'S') {
        float d = min(z.x, min(z.y, z.z));
        z = V(d, d, d);
      }
      p.h = vmax(z * 0.5f, V(0.002f, 0.002f, 0.002f));
      if (form == "H") {
        char comma;
        s >> p.ring >> comma >> p.h.x >> comma >> p.h.y;
        p.shape = 'H';
        p.h = V(p.h.x * 0.5f, p.h.y * 0.5f, p.ring);
      } else if (form == "P") {
        p.painted = true;
      } else if (form == "C") {
        char comma;
        s >> p.bite.x >> comma >> p.bite.y;
        p.painted = p.bitten = true;
      } else if (form == "T") {
        string points, ends[2];
        s >> points >> p.flat >> ends[0] >> ends[1];
        for (int e = 0; e < 2; e++)
          if (sscanf(ends[e].c_str(), "%f,%f,%f", &p.cut[e].x, &p.cut[e].y, &p.cut[e].z) == 3) {
            p.cut[e] = unit(p.cut[e]) * (e == 0 ? -1.f : 1.f);
            p.cuts[e] = true;
          }
        p.shape = 'T';
        std::istringstream list(points);
        float thick = 0, slim = 1e9f;
        for (string one; std::getline(list, one, ';');) {
          V q;
          float r;
          sscanf(one.c_str(), "%f,%f,%f,%f", &q.x, &q.y, &q.z, &r);
          p.tube.push_back({q, r});
          thick = max(thick, r);
          slim = min(slim, r);
        }
        p.h = V(thick, max(slim, thick * 0.35f), max(thick, len(p.tube.back().first - p.tube[0].first) / 2));
      }
      p.index = m.prims.size();
      p.bounds();
      m.prims.push_back(p);
      m.text += row + "\n";
    }
  }
  std::atomic<size_t> next(0);
  std::mutex lock;
  std::map<uint64_t, string> blobs;
  vector<string> index(models.size());
  size_t tris = 0, shared = 0, groups = 0, fresh = 0;
  auto work = [&] {
    for (size_t k; (k = next++) < models.size();) {
      Model &m = models[k];
      char name[40];
      snprintf(name, sizeof name, "/%016llx", (unsigned long long)hash(m.text, hash(VERSION)));
      string file = cache.empty() ? "" : cache + name;
      string saved;
      if (!file.empty()) {
        std::ifstream f(file, std::ios::binary);
        std::stringstream b;
        b << f.rdbuf();
        saved = b.str();
      }
      vector<std::pair<string, string>> parts; // index line without its id, blob
      if (saved.empty()) {
        sculpt(m);
        for (Group &g : m.groups)
          if (!g.blob.empty()) parts.push_back({line(m, g, hash(g.blob)), g.blob});
        for (auto &p : parts) {
          uint32_t a = p.first.size(), b = p.second.size();
          saved.append((char *)&a, 4).append((char *)&b, 4).append(p.first).append(p.second);
        }
        if (!file.empty()) std::ofstream(file, std::ios::binary) << saved;
        fresh++;
      } else
        for (size_t at = 0; at < saved.size();) {
          uint32_t a, b;
          memcpy(&a, &saved[at], 4);
          memcpy(&b, &saved[at + 4], 4);
          parts.push_back({saved.substr(at + 8, a), saved.substr(at + 8 + a, b)});
          at += 8 + a + b;
        }
      std::lock_guard<std::mutex> hold(lock);
      index[k] = "M " + m.key + "\n";
      for (auto &p : parts) {
        index[k] += p.first;
        groups++;
        uint64_t id = strtoull(p.first.c_str() + 2, nullptr, 16);
        if (blobs.emplace(id, p.second).second)
          tris += (unsigned char)p.second[2] | (unsigned char)p.second[3] << 8;
        else
          shared++;
      }
      m.groups.clear();
      m.groups.shrink_to_fit();
    }
  };
  vector<std::thread> pool;
  for (int k = 0; k < 4; k++) pool.emplace_back(work);
  for (auto &t : pool) t.join();
  std::ofstream idx(out + "/index.txt"), bin(out + "/meshes.bin", std::ios::binary);
  size_t at = 0;
  for (auto &b : blobs) {
    char buf[80];
    snprintf(buf, sizeof buf, "B %016llx %zu %zu\n", (unsigned long long)b.first, at, b.second.size());
    idx << buf;
    bin << b.second;
    at += b.second.size();
  }
  for (string &s : index) idx << s;
  if (fresh) printf("triangles: round %zu, block %zu, cylinder %zu, wedge %zu, hoop %zu, marking %zu\n", spent[0].load(), spent[1].load(), spent[2].load(), spent[3].load(), spent[4].load(), spent[5].load());
  printf("%zu models (%zu new), %zu pieces, %zu shared, %zu triangles, %.2f MB\n", models.size(), fresh, groups, shared, tris, at / 1e6);
}
#endif
