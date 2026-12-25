// Turns the map's props, drawn with simple parts, into detailed models: leafy crowns, chiselled rocks, planks, bricks,
// roof tiles, crystals, cloth. Colours and soft shadows are painted into the corners, so one prop is one or two meshes.
//
//   scenery recipes.txt out-folder [cache-folder]
//
// recipes.txt:  M <key>
//               P <E|S|B|C|W> size(3) cframe(12) rgb(3) material transparency reflectance form…
// `form` says what a part really is. "-" goes by shape and material. The part itself always shapes the soft shadows.
//   skip                       only there for the simple version and the shadows
//   off                        only there for the simple version
//   limb sides flare p;p;…     a trunk or branch through points x,y,z,r seen from the part; flare > 0 grows roots
//   leaf size                  foliage with leaves of this size
//   frond width p;p;…          a palm leaf along points x,y,z seen from the part
//   skirt points droop         one layer of a fir tree
//   blades n                   a tuft of grass
//   flower petals rrggbb       a flower with this heart, filling the part
//   cover n rrggbb             small plants spread over the part's area
//   gem lean                   a crystal standing on the part's bottom
//   flags n                    paving: the slab broken into n stones
//   tiles rows cols            roof tiles on the part's upper side, rows go along X
//   turn sides lobes depth p;… a turned shape with outline r,y from the bottom up (from the part's middle)
//   cut bevel p;p;…            a flat shape with outline x,y as thick as the part's Z
//   cloth waves                cloth hanging from its upper edge
//   boards axis                planks running along x, y or z
//   bricks high wide           courses of stones
//   smooth | rough | log       a plain, a chiselled, a wooden surface whatever the material says
//   flame                      a flame, also "drop"
//   hull seats rrggbb          a boat built of planks, bow towards -Z, with a painted stripe
//   sail belly rrggbb p;p;p;p  a sail filled by the wind, between three or four points seen from the part, with stripes
#define SCULPT_LIB
#include "sculpt.cpp"

static float srgb(int v) { return v / 255.f; }

struct Dot {
  V p, n, c;
  float light = 1;
};
struct Solid {
  vector<Dot> v;
  vector<unsigned> i;
  int put(V p, V n, V c) {
    v.push_back({p, n, c, 1});
    return int(v.size()) - 1;
  }
  void tri(int a, int b, int c) { i.insert(i.end(), {unsigned(a), unsigned(b), unsigned(c)}); }
  void quad(int a, int b, int c, int d) {
    tri(a, b, c);
    tri(a, c, d);
  }
  void add(const Solid &o) {
    unsigned base = v.size();
    v.insert(v.end(), o.v.begin(), o.v.end());
    for (unsigned k : o.i) i.push_back(k + base);
  }
};
struct Rng {
  uint64_t s;
  float operator()(float a, float b) {
    s = s * 6364136223846793005ull + 1442695040888963407ull;
    return a + (b - a) * float((s >> 33) & 0xffffff) / float(0xffffff);
  }
};
static V mix(V a, V b, float t) { return a + (b - a) * t; }
static V tone(V c, float k) { return V(clamp(c.x * k, 0, 1), clamp(c.y * k, 0, 1), clamp(c.z * k, 0, 1)); }
static V lift(V c, float k) { return mix(c, V(1, 1, 1), k); }
// darker the way paint gets darker: a little towards blue-violet, and richer
static V shadow(V c, float k) { return V(c.x * (1 - k), c.y * (1 - k * 0.96f), c.z * (1 - k * 0.78f)); }
static float noise(V p) { // smooth value noise, -1 … 1
  auto h = [](int x, int y, int z) {
    unsigned n = unsigned(x) * 374761393u + unsigned(y) * 668265263u + unsigned(z) * 2147483647u;
    n = (n ^ (n >> 13)) * 1274126177u;
    return float((n ^ (n >> 16)) & 0xffff) / 32767.5f - 1;
  };
  int x = int(std::floor(p.x)), y = int(std::floor(p.y)), z = int(std::floor(p.z));
  float fx = p.x - x, fy = p.y - y, fz = p.z - z;
  fx = fx * fx * (3 - 2 * fx);
  fy = fy * fy * (3 - 2 * fy);
  fz = fz * fz * (3 - 2 * fz);
  float r = 0;
  for (int k = 0; k < 8; k++)
    r += h(x + (k & 1), y + (k >> 1 & 1), z + (k >> 2)) * (k & 1 ? fx : 1 - fx) * (k & 2 ? fy : 1 - fy) * (k & 4 ? fz : 1 - fz);
  return r;
}
static void across(V n, V &u, V &w) { // u × w = n
  u = unit(cross(std::fabs(n.y) < 0.9f ? V(0, 1, 0) : V(1, 0, 0), n));
  w = cross(n, u);
}

struct Part : Prim {
  vector<string> form;
  V color;
  string kind() const { return form.empty() ? "-" : form[0]; }
  float num(size_t k, float other) const { return k < form.size() ? float(atof(form[k].c_str())) : other; }
};
static vector<V> points(const string &s, vector<float> *fourth = nullptr) {
  vector<V> r;
  std::istringstream list(s);
  for (string one; std::getline(list, one, ';');) {
    V q;
    float f = 0;
    sscanf(one.c_str(), "%f,%f,%f,%f", &q.x, &q.y, &q.z, &f);
    r.push_back(q);
    if (fourth) fourth->push_back(f);
  }
  return r;
}
static V hex(const string &s) {
  unsigned c = strtoul(s.c_str(), nullptr, 16);
  return V(srgb(c >> 16 & 255), srgb(c >> 8 & 255), srgb(c & 255));
}

// ---- convex solids with worn edges ------------------------------------------------------------------------------
struct Plane {
  V n;
  float d;
};
struct Poly {
  vector<V> corner;
  vector<vector<int>> face;
  vector<V> normal;
};
static Poly hull(const vector<Plane> &planes, float extent) {
  Poly r;
  float big = extent * 8, near = extent * 0.003f;
  for (size_t k = 0; k < planes.size(); k++) {
    V u, w, n = planes[k].n, o = n * planes[k].d;
    across(n, u, w);
    vector<V> loop = {o - u * big - w * big, o + u * big - w * big, o + u * big + w * big, o - u * big + w * big};
    for (size_t j = 0; j < planes.size() && !loop.empty(); j++) {
      if (j == k) continue;
      const Plane &c = planes[j];
      if (dot(c.n, n) > 0.9999f) {
        if (c.d < planes[k].d || (c.d == planes[k].d && j < k)) loop.clear();
        continue;
      }
      vector<V> next;
      for (size_t a = 0; a < loop.size(); a++) {
        V p = loop[a], q = loop[(a + 1) % loop.size()];
        float dp = dot(c.n, p) - c.d, dq = dot(c.n, q) - c.d;
        if (dp <= 0) next.push_back(p);
        if ((dp < 0 && dq > 0) || (dp > 0 && dq < 0)) next.push_back(p + (q - p) * (dp / (dp - dq)));
      }
      loop = next;
    }
    vector<int> ids;
    for (V p : loop) {
      int id = -1;
      for (size_t c = 0; c < r.corner.size(); c++)
        if (len(r.corner[c] - p) < near) id = c;
      if (id < 0) {
        id = r.corner.size();
        r.corner.push_back(p);
      }
      if (ids.empty() || (ids.back() != id && ids[0] != id)) ids.push_back(id);
    }
    if (ids.size() < 3) continue;
    r.face.push_back(ids);
    r.normal.push_back(n);
  }
  return r;
}
struct Wear { // how a cut solid is painted
  float bevel = 0.1f, vary = 0.05f, edge = 1.14f, grain = 0;
  int along = -1; // the axis of the grain
};
static void carve(Solid &out, const Poly &p, const Part &part, V color, Rng &rng, const Wear &w) {
  vector<vector<std::pair<int, int>>> around(p.corner.size()); // corner → (face, vertex of the bevel)
  std::map<std::pair<int, int>, std::pair<int, int>> edge;
  auto place = [&](V q, V n, V c) { return out.put(part.out(q), unit(part.turn(n)), c); };
  vector<V> mean(p.corner.size());
  for (size_t f = 0; f < p.face.size(); f++)
    for (int c : p.face[f]) mean[c] = mean[c] + p.normal[f];
  for (size_t f = 0; f < p.face.size(); f++) {
    auto &loop = p.face[f];
    int n = loop.size();
    V mid, normal = p.normal[f];
    for (int c : loop) mid = mid + p.corner[c] * (1.f / n);
    V c = tone(color, 1 + w.vary * rng(-1, 1));
    vector<V> in;
    for (int k : loop) {
      V d = mid - p.corner[k];
      float l = len(d);
      in.push_back(p.corner[k] + d * (min(w.bevel * 1.25f, l * 0.35f) / max(l, 1e-6f)));
    }
    int base = out.v.size();
    if (w.grain > 0 && w.along >= 0 && std::fabs(normal[w.along]) < 0.5f && n == 4) { // streaks along the wood
      V a, b;
      int s0 = std::fabs(unit(in[1] - in[0])[w.along]) > 0.7f ? 0 : 1; // in[s0] → in[s0+1] runs with the grain
      V p0 = in[s0], p1 = in[(s0 + 1) % 4], q0 = in[(s0 + 3) % 4], q1 = in[(s0 + 2) % 4];
      float wide = len(q0 - p0);
      int strips = int(clamp(wide / w.grain, 1, 5));
      float t0 = 0;
      for (int k = 0; k < strips; k++) {
        float t1 = k + 1 == strips ? 1 : clamp((k + 1 + rng(-0.25f, 0.25f)) / strips, 0, 1);
        V cc = tone(c, 1 + rng(-0.09f, 0.07f));
        int i0 = place(mix(p0, q0, t0), normal, cc), i1 = place(mix(p1, q1, t0), normal, cc), i2 = place(mix(p1, q1, t1), normal, tone(cc, 0.95f)), i3 = place(mix(p0, q0, t1), normal, tone(cc, 0.95f));
        out.quad(i0, i1, i2, i3);
        t0 = t1;
      }
    } else {
      V worn = tone(c, 1 + (w.edge - 1) * 0.45f);
      float least = 1e9f;
      for (V q : in) least = min(least, len(mid - q));
      float step = min(w.bevel * 1.6f, least * 0.4f);
      if (least > w.bevel * 1.2f) { // the paint is worn along the edges
        for (V q : in) place(q, normal, worn);
        for (V q : in) place(q + (mid - q) * (step / len(mid - q)), normal, c);
        for (int k = 0; k < n; k++) out.quad(base + k, base + (k + 1) % n, base + n + (k + 1) % n, base + n + k);
        for (int k = 1; k + 1 < n; k++) out.tri(base + n, base + n + k, base + n + k + 1);
      } else {
        for (V q : in) place(q, normal, c);
        for (int k = 1; k + 1 < n; k++) out.tri(base, base + k, base + k + 1);
      }
    }
    V rim = lift(tone(c, w.edge), max(0.f, w.edge - 1) * 0.35f);
    int skin = out.v.size();
    for (int k = 0; k < n; k++) {
      place(in[k], normal * 0.45f + unit(mean[loop[k]]) * 0.55f, rim);
      around[loop[k]].push_back({int(f), skin + k});
    }
    for (int k = 0; k < n; k++) edge[{loop[k], loop[(k + 1) % n]}] = {skin + k, skin + (k + 1) % n};
  }
  for (auto &e : edge) {
    auto o = edge.find({e.first.second, e.first.first});
    if (e.first.first > e.first.second || o == edge.end()) continue;
    out.quad(e.second.first, o->second.second, o->second.first, e.second.second);
  }
  for (size_t c = 0; c < around.size(); c++) {
    if (around[c].size() < 3) continue;
    V u, v, n = unit(mean[c]), mid;
    across(n, u, v);
    for (auto &a : around[c]) mid = mid + part.in(out.v[a.second].p) * (1.f / around[c].size());
    std::sort(around[c].begin(), around[c].end(), [&](auto &a, auto &b) {
      V x = part.in(out.v[a.second].p) - mid, y = part.in(out.v[b.second].p) - mid;
      return std::atan2(dot(x, v), dot(x, u)) < std::atan2(dot(y, v), dot(y, u));
    });
    for (size_t k = 1; k + 1 < around[c].size(); k++) out.tri(around[c][0].second, around[c][k].second, around[c][k + 1].second);
  }
}
static vector<Plane> box(V h) { return {{V(1, 0, 0), h.x}, {V(-1, 0, 0), h.x}, {V(0, 1, 0), h.y}, {V(0, -1, 0), h.y}, {V(0, 0, 1), h.z}, {V(0, 0, -1), h.z}}; }
static vector<Plane> wedge(V h) { return {{V(1, 0, 0), h.x}, {V(-1, 0, 0), h.x}, {V(0, -1, 0), h.y}, {V(0, 0, 1), h.z}, {unit(V(0, h.z, -h.y)), 0}}; }
static void chip(vector<Plane> &planes, V h, int count, float deep, Rng &rng) { // knocks off edges and corners
  float thin = min(h.x, min(h.y, h.z));
  for (Plane &p : planes) p.n = unit(p.n + V(rng(-1, 1), rng(-1, 1), rng(-1, 1)) * 0.035f);
  for (int k = 0; k < count; k++) {
    V s(rng(0, 1) < 0.5f ? -1 : 1, rng(0, 1) < 0.4f ? -1 : 1, rng(0, 1) < 0.5f ? -1 : 1);
    int none = int(rng(0, 3.99f)); // 3: a corner
    V n = s * V(none == 0 ? 0.12f : 1, none == 1 ? 0.12f : 1, none == 2 ? 0.12f : 1);
    n = unit(n * V(rng(0.6f, 1.3f), rng(0.6f, 1.3f), rng(0.6f, 1.3f)));
    float reach = std::fabs(n.x) * h.x + std::fabs(n.y) * h.y + std::fabs(n.z) * h.z;
    planes.push_back({n, reach - thin * rng(0.4f, 1) * deep});
  }
}
static vector<Plane> boulder(V h, int count, Rng &rng) {
  vector<Plane> r;
  float spin = rng(0, 6.28f);
  for (int k = 0; k < count; k++) {
    float y = 1 - 2 * (k + 0.5f) / count, s = std::sqrt(1 - y * y), t = k * 2.399963f + spin;
    V u = unit(V(std::cos(t) * s, y, std::sin(t) * s) + V(rng(-1, 1), rng(-1, 1), rng(-1, 1)) * 0.24f);
    V n = unit(u / h);
    r.push_back({n, dot(n, u * h) * rng(0.84f, 0.99f)});
  }
  return r;
}

// ---- round things -----------------------------------------------------------------------------------------------
struct Ring {
  float r, y, k; // k: brightness
};
// turned around an axis (0: X, 1: Y); corners sharper than 40° stay sharp
static void turned(Solid &out, const Part &part, int axis, vector<Ring> o, int sides, V color, int lobes = 0, float depth = 0, Rng *rng = nullptr, float bump = 0) {
  int n = o.size();
  vector<V> slope(n); // normal of the piece k → k+1: x outwards, y up
  for (int k = 0; k + 1 < n; k++) slope[k] = unit(V(o[k + 1].y - o[k].y, o[k].r - o[k + 1].r, 0));
  vector<float> dent(sides, 0.f);
  if (rng)
    for (float &d : dent) d = (*rng)(-1, 1) * bump;
  for (int k = 0; k + 1 < n; k++) {
    if (len(V(o[k + 1].y - o[k].y, o[k].r - o[k + 1].r, 0)) < 1e-5f) continue;
    V na = slope[k], nb = slope[k];
    if (k > 0 && dot(slope[k - 1], slope[k]) > 0.76f) na = unit(slope[k - 1] + slope[k]);
    if (k + 2 < n && dot(slope[k + 1], slope[k]) > 0.76f) nb = unit(slope[k + 1] + slope[k]);
    int base = out.v.size();
    for (int s = 0; s < sides; s++) {
      float t = s * float(M_PI) * 2 / sides, c = std::cos(t), z = std::sin(t);
      float wave = lobes > 0 ? 1 + depth * (0.5f * std::cos(t * lobes) - 0.5f) : 1, side = lobes > 0 ? depth * 0.5f * lobes * std::sin(t * lobes) : 0;
      wave += dent[s];
      for (int e = 0; e < 2; e++) {
        const Ring &q = o[k + e];
        V m = e ? nb : na;
        V p(c * q.r * wave, q.y, z * q.r * wave), nn = unit(V(c * m.x - z * side * m.x, m.y, z * m.x + c * side * m.x));
        if (axis == 0) {
          p = V(p.y, p.z, p.x);
          nn = V(nn.y, nn.z, nn.x);
        }
        float shade = q.k * (lobes > 0 ? 1 + depth * 0.7f * (std::cos(t * lobes) - 0.4f) : 1) * (1 + dent[s] * 0.8f);
        out.put(part.out(p), unit(part.turn(nn)), tone(color, shade));
      }
    }
    for (int s = 0; s < sides; s++) {
      int a = base + s * 2, b = base + (s + 1) % sides * 2;
      if (o[k].r > 1e-4f) out.tri(a, b + 1, b);
      if (o[k + 1].r > 1e-4f) out.tri(a, a + 1, b + 1);
    }
  }
}
static int sidesFor(float r) { return int(clamp(std::sqrt(r) * 13, 10, 64)); }
static void ballish(Solid &out, const Part &p, V color, float error, float bumps, Rng &rng) {
  Prim q = p;
  Mesh m = ellipsoid(q, error);
  V seed(rng(0, 99), rng(0, 99), rng(0, 99));
  unsigned base = out.v.size();
  float big = max(p.h.x, max(p.h.y, p.h.z));
  for (Vert &v : m.v) {
    float k = bumps > 0 ? noise((v.p - p.t) * (2.2f / big) + seed) : 0;
    out.put(v.p + v.n * (k * bumps * p.thin()), v.n, tone(color, 0.94f + 0.1f * v.n.y + k * bumps * 0.5f));
  }
  for (unsigned k : m.i) out.i.push_back(k + base);
}
static void staves(Solid &out, const Part &p, V color, Rng &rng) { // a barrel
  float R = min(p.h.y, p.h.z), H = p.h.x;
  int n = int(clamp(R * 8, 9, 18));
  for (int k = 0; k < n; k++) {
    V c = tone(color, 1 + rng(-0.13f, 0.1f));
    int base = out.v.size();
    for (int y = 0; y < 5; y++)
      for (int x = 0; x < 4; x++) {
        const float cut[4] = {0.0f, 0.12f, 0.88f, 1.0f};
        float t = (k + cut[x]) * 6.2832f / n, v = y / 2.f - 1, r = R * (1.06f - 0.13f * v * v) * (x == 0 || x == 3 ? 0.965f : 1);
        V o(0, std::cos(t), std::sin(t));
        out.put(p.out(o * r + V(v * H, 0, 0)), unit(p.turn(o + V(v * 0.12f, 0, 0))), tone(c, (x == 0 || x == 3 ? 0.62f : 1) * (0.95f + 0.05f * v)));
      }
    for (int y = 0; y < 4; y++)
      for (int x = 0; x < 3; x++) {
        int a = base + y * 4 + x;
        out.quad(a, a + 1, a + 5, a + 4);
      }
  }
  for (int s = -1; s <= 1; s += 2) { // the lid lies a little lower
    int rim = out.v.size();
    for (int k = 0; k < n; k++)
      for (int e = 0; e < 3; e++) {
        float t = k * 6.2832f / n;
        V o(0, std::cos(t), std::sin(t));
        out.put(p.out(o * (R * (e == 0 ? 0.93f : 0.82f)) + V(s * H * (e == 2 ? 0.93f : 1), 0, 0)), unit(p.turn(e == 1 ? o * -1.f + V(s, 0, 0) : V(s, 0, 0))), tone(color, e == 0 ? 1.25f : e == 1 ? 1.1f : 0.8f));
      }
    int mid = out.put(p.out(V(s * H * 0.93f, 0, 0)), unit(p.turn(V(s, 0, 0))), tone(color, 0.95f));
    for (int k = 0; k < n; k++) {
      int a = rim + k * 3, b = rim + (k + 1) % n * 3;
      if (s > 0) {
        out.quad(a, b, b + 1, a + 1);
        out.quad(a + 1, b + 1, b + 2, a + 2);
        out.tri(a + 2, b + 2, mid);
      } else {
        out.quad(a, a + 1, b + 1, b);
        out.quad(a + 1, a + 2, b + 2, b + 1);
        out.tri(b + 2, a + 2, mid);
      }
    }
  }
}
// a trunk: through points, with bark
static void limb(Solid &out, vector<V> at, vector<float> r, int sides, float flare, V color, bool bark, bool cut, Rng &rng) {
  vector<V> p;
  vector<float> w;
  float total = 0;
  for (size_t k = 0; k + 1 < at.size(); k++) total += len(at[k + 1] - at[k]);
  for (size_t k = 0; k + 1 < at.size(); k++) { // a smooth line
    V a = at[k ? k - 1 : 0], b = at[k], c = at[k + 1], d = at[min(k + 2, at.size() - 1)];
    int steps = max(1, int(len(c - b) / max(total / 7, 0.7f) + 0.5f));
    if (at.size() == 2) steps = min(steps, 3);
    for (int s = 0; s < steps; s++) {
      float t = float(s) / steps, t2 = t * t, t3 = t2 * t;
      p.push_back((b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t2 + (b * 3 - a - c * 3 + d) * t3) * 0.5f);
      w.push_back(r[k] + (r[k + 1] - r[k]) * t);
    }
  }
  p.push_back(at.back());
  w.push_back(r.back());
  if (flare > 0) { // more rings where the roots spread
    V a = p[0], b = p[1];
    float ra = w[0], rb = w[1];
    p.insert(p.begin() + 1, {mix(a, b, 0.3f), mix(a, b, 0.62f)});
    w.insert(w.begin() + 1, {ra + (rb - ra) * 0.3f, ra + (rb - ra) * 0.62f});
  }
  vector<float> ridge(sides);
  for (int s = 0; s < sides; s++) ridge[s] = bark ? (s % 2 ? -1 : 1) * rng(0.4f, 1) : 0;
  V u, v, n = unit(p[1] - p[0]);
  across(n, u, v);
  float run = 0, spin = rng(-0.25f, 0.25f), lobe = rng(0, 6.28f);
  int first = out.v.size(), rings = p.size();
  for (int k = 0; k < rings; k++) {
    V next = unit(p[min(k + 1, rings - 1)] - p[max(k - 1, 0)]);
    u = unit(u - next * dot(u, next));
    v = cross(next, u);
    if (k) run += len(p[k] - p[k - 1]);
    float t = run / max(total, 1e-3f), spread = flare > 0 ? flare * std::pow(max(0.f, 1 - run / max(w[0] * 3.2f, 1e-3f)), 2.2f) : 0;
    float knot = bark && k > 0 && k + 1 < rings ? 1 + 0.05f * rng(-1, 1) : 1;
    for (int s = 0; s < sides; s++) {
      float a = s * float(M_PI) * 2 / sides + run * spin / max(w[0], 0.3f) * 0.25f;
      float toe = 0.5f + 0.5f * std::cos(a * 5 + lobe), rad = w[k] * knot * (1 + 0.075f * ridge[s]) * (1 + spread * (0.35f + 1.3f * toe * toe));
      V o = u * std::cos(a) + v * std::sin(a);
      V nn = unit(o + next * (spread * 0.9f) + o * 0);
      float shade = (bark ? 1 + 0.13f * ridge[s] + 0.05f * noise(p[k] * 1.7f + o * 2) : 1) * (0.86f + 0.2f * t);
      out.put(p[k] + o * rad, nn, tone(color, shade));
    }
  }
  for (int k = 0; k + 1 < rings; k++)
    for (int s = 0; s < sides; s++) {
      int a = first + k * sides + s, b = first + k * sides + (s + 1) % sides;
      out.quad(a, b, b + sides, a + sides);
    }
  V end = unit(p[rings - 1] - p[rings - 2]);
  for (int e = 0; e < 2; e++) { // the ends: growth rings when cut, else a soft tip
    int ring = first + (e ? (rings - 1) * sides : 0);
    V dir = e ? end : unit(p[0] - p[1]), mid = e ? p.back() : p[0];
    float rad = e ? w.back() : w[0];
    if (!cut) {
      int tip = out.put(mid + dir * rad * 0.5f, dir, tone(color, 0.95f));
      for (int s = 0; s < sides; s++)
        if (e)
          out.tri(ring + s, ring + (s + 1) % sides, tip);
        else
          out.tri(ring + (s + 1) % sides, ring + s, tip);
      continue;
    }
    V pale = lift(tone(color, 1.35f), 0.18f);
    int last = -1;
    for (int j = 0; j < 4; j++) {
      float k = j == 0 ? 1.f : j == 1 ? 0.8f : j == 2 ? 0.42f : 0.f;
      V cc = j == 0 ? tone(color, 0.8f) : j == 2 ? tone(pale, 0.86f) : pale;
      int row = out.v.size();
      for (int s = 0; s < sides; s++) out.put(mid + (out.v[ring + s].p - mid) * k + dir * 0.01f, dir, cc);
      if (last >= 0)
        for (int s = 0; s < sides; s++) {
          int a = last + s, b = last + (s + 1) % sides, c = row + s, d = row + (s + 1) % sides;
          if (e)
            out.quad(a, b, d, c);
          else
            out.quad(b, a, c, d);
        }
      last = row;
    }
  }
}

// ---- plants -----------------------------------------------------------------------------------------------------
// one leaf, folded along its middle; `soft` is the normal it is lit with
static void leaf(Solid &out, V foot, V dir, V side, V up, float l, float w, V soft, V low, V high, float bend, bool both) {
  int a = out.put(foot, soft, low);
  int b = out.put(foot + dir * (l * 0.46f) + side * (w * 0.5f) + up * (w * 0.16f), unit(soft + side * 0.25f), mix(low, high, 0.6f));
  int c = out.put(foot + dir * l - up * (l * bend), soft, high);
  int d = out.put(foot + dir * (l * 0.46f) - side * (w * 0.5f) + up * (w * 0.16f), unit(soft - side * 0.25f), mix(low, high, 0.6f));
  bool turn = dot(cross(out.v[b].p - out.v[a].p, out.v[c].p - out.v[a].p), soft) < 0;
  if (turn) std::swap(b, d);
  out.tri(a, b, c);
  out.tri(a, c, d);
  if (both) {
    int back[4], front[4] = {a, b, c, d};
    for (int k = 0; k < 4; k++) back[k] = out.put(out.v[front[k]].p, out.v[front[k]].n, tone(out.v[front[k]].c, 0.86f));
    out.tri(back[0], back[2], back[1]);
    out.tri(back[0], back[3], back[2]);
  }
}
static V onSkin(const Part &p, Rng &rng, V &n) { // a random point on a part, evenly spread
  if (p.shape == 'E' || p.shape == 'S') {
    for (int k = 0; k < 20; k++) {
      float y = rng(-1, 1), t = rng(0, 6.2832f), s = std::sqrt(1 - y * y);
      V u(std::cos(t) * s, y, std::sin(t) * s);
      V g = u / p.h;
      if (rng(0, 1) < len(g) * p.thin()) {
        n = unit(p.turn(g));
        return p.out(u * p.h);
      }
    }
  }
  if (p.shape == 'C') {
    float R = min(p.h.y, p.h.z), side = 4 * p.h.x * R * float(M_PI), cap = R * R * float(M_PI) * 2, t = rng(0, 6.2832f);
    V o(0, std::cos(t), std::sin(t));
    if (rng(0, side + cap) < side) {
      n = p.turn(o);
      return p.out(o * R + V(rng(-p.h.x, p.h.x), 0, 0));
    }
    float s = rng(0, 1) < 0.5f ? -1 : 1;
    n = p.turn(V(s, 0, 0));
    return p.out(o * (R * std::sqrt(rng(0, 1))) + V(p.h.x * s, 0, 0));
  }
  float a = p.h.y * p.h.z, b = p.h.x * p.h.z, c = p.h.x * p.h.y, k = rng(0, a + b + c), s = rng(0, 1) < 0.5f ? -1 : 1;
  int f = k < a ? 0 : k < a + b ? 1 : 2;
  V q(rng(-p.h.x, p.h.x), rng(-p.h.y, p.h.y), rng(-p.h.z, p.h.z)), m;
  q[f] = p.h[f] * s;
  m[f] = s;
  n = p.turn(m);
  return p.out(q);
}
static float area(const Part &p) {
  if (p.shape == 'B') return 8 * (p.h.x * p.h.y + p.h.y * p.h.z + p.h.x * p.h.z);
  if (p.shape == 'C') return 4 * float(M_PI) * p.h.x * p.h.y + 2 * float(M_PI) * p.h.y * p.h.y;
  float e = 1.6f, x = std::pow(p.h.x * p.h.y, e), y = std::pow(p.h.y * p.h.z, e), z = std::pow(p.h.x * p.h.z, e);
  return 4 * float(M_PI) * std::pow((x + y + z) / 3, 1 / e);
}
static void foliage(Solid &out, const vector<const Part *> &puffs, Rng &rng) {
  if (puffs.empty()) return;
  V lo(1e9, 1e9, 1e9), hi(-1e9, -1e9, -1e9);
  for (auto p : puffs) {
    lo = vmin(lo, p->lo);
    hi = vmax(hi, p->hi);
  }
  V mid = (lo + hi) * 0.5f, half = (hi - lo) * 0.5f;
  mid.y -= half.y * 0.25f;
  auto paint = [&](V p, const Part *own) { // neighbours bleed into each other
    V c = own->color;
    float all = 1;
    for (auto o : puffs) {
      if (o == own) continue;
      float d = o->dist(p), k = std::exp(-max(d, 0.f) / (o->thin() * 0.35f)) * 0.8f;
      c = c + o->color * k;
      all += k;
    }
    return c * (1 / all);
  };
  for (auto p : puffs) {
    float size = p->kind() == "leaf" ? p->num(1, 1.1f) : clamp((p->h.x + p->h.y + p->h.z) / 3 * 0.46f, 0.3f, 1.25f);
    // the dark inside
    Part in = *p;
    in.h = vmax(p->h - V(1, 1, 1) * (size * 0.16f), p->h * 0.6f);
    Solid core;
    if (p->shape == 'B' || p->shape == 'C') {
      Wear w;
      w.bevel = p->thin() * 0.3f;
      if (p->shape == 'B')
        carve(core, hull(box(in.h), p->h.x + p->h.y + p->h.z), in, shadow(p->color, 0.42f), rng, w);
      else
        turned(core, in, 0, {{0, -in.h.x, 1}, {in.h.y, -in.h.x, 1}, {in.h.y, in.h.x, 1}, {0, in.h.x, 1}}, 14, shadow(p->color, 0.42f));
    } else
      {
      const Mesh &m = ball(1);
      V seed(rng(0, 99), rng(0, 99), rng(0, 99));
      for (const Vert &v : m.v) core.put(in.out(v.p * in.h * (1 + 0.1f * noise(v.p * 2.2f + seed))), unit(in.turn(v.p / in.h)), shadow(p->color, 0.42f));
      core.i = m.i;
      }
    for (Dot &d : core.v) d.n = unit(d.n * 0.4f + (d.p - mid) / half * 0.6f);
    out.add(core);
    int count = int(area(*p) / (size * size * 0.34f));
    for (int k = 0; k < count; k++) {
      V n, at = onSkin(*p, rng, n);
      bool hidden = false;
      for (auto o : puffs)
        if (o != p && o->dist(at) < -size * 0.12f) hidden = true;
      if (hidden) continue;
      if (n.y < -0.55f && rng(0, 1) < 0.55f) continue; // few leaves look straight down
      V u, w;
      across(n, u, w);
      float t = rng(0, 6.2832f);
      V dir = unit(u * std::cos(t) + w * std::sin(t) + V(0, -0.45f, 0)); // they hang a little
      dir = unit(dir - n * dot(dir, n));
      dir = unit(dir + n * rng(0.18f, 0.62f));
      V side = unit(cross(dir, n)), up = unit(cross(side, dir));
      V ball = unit((at - mid) / half), soft = unit(ball * 0.62f + n * 0.5f + up * 0.12f);
      float high = clamp((at.y - lo.y) / max(hi.y - lo.y, 0.1f), 0, 1);
      V c = paint(at, p);
      c = mix(shadow(c, 0.3f), lift(tone(c, 1.08f), 0.06f), clamp(high * 1.15f + rng(-0.2f, 0.2f), 0, 1));
      c = tone(c, rng(0.93f, 1.07f));
      float l = size * rng(0.85f, 1.25f);
      leaf(out, at - n * (size * 0.12f) - dir * (l * 0.35f), dir, side, up, l, l * rng(0.58f, 0.74f), soft, shadow(c, 0.2f), lift(tone(c, 1.1f), 0.07f), 0.12f, false);
    }
  }
}
static void frond(Solid &out, const Part &p, Rng &rng) {
  float wide = p.num(1, 2);
  vector<V> at = points(p.form.size() > 2 ? p.form[2] : ""), line;
  for (V &q : at) q = p.out(q);
  if (at.size() < 2) return;
  for (size_t k = 0; k + 1 < at.size(); k++) {
    V a = at[k ? k - 1 : 0], b = at[k], c = at[k + 1], d = at[min(k + 2, at.size() - 1)];
    for (int s = 0; s < 5; s++) {
      float t = s / 5.f, t2 = t * t, t3 = t2 * t;
      line.push_back((b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t2 + (b * 3 - a - c * 3 + d) * t3) * 0.5f);
    }
  }
  line.push_back(at.back());
  int n = line.size();
  V color = p.color;
  for (int k = 0; k + 1 < n; k++) {
    float t = float(k) / (n - 1);
    V dir = unit(line[k + 1] - line[k]), side = unit(cross(dir, V(0, 1, 0))), up = cross(side, dir);
    float r0 = 0.13f * wide * (1 - t * 0.8f) * 0.5f, r1 = 0.13f * wide * (1 - (t + 1.f / n) * 0.8f) * 0.5f;
    V rib = lift(tone(color, 1.05f), 0.22f);
    int a = out.put(line[k] + side * r0, unit(side + up), rib), b = out.put(line[k] + up * r0, up, rib), c = out.put(line[k] - side * r0, unit(up - side), rib);
    int d = out.put(line[k + 1] + side * r1, unit(side + up), rib), e = out.put(line[k + 1] + up * r1, up, rib), f = out.put(line[k + 1] - side * r1, unit(up - side), rib);
    out.quad(a, d, e, b);
    out.quad(b, e, f, c);
    out.quad(c, f, d, a);
    float full = std::sin(clamp(t * 1.05f + 0.16f, 0, 1) * float(M_PI) * 0.86f);
    for (int s = -1; s <= 1; s += 2) {
      float l = wide * full * rng(0.92f, 1.1f), w = len(line[k + 1] - line[k]) * 1.25f;
      V out_ = unit(side * float(s) + dir * (0.55f + t * 0.6f) - up * (0.28f + t * 0.2f)), across_ = unit(cross(out_, up)), top = unit(cross(across_, out_));
      V low = tone(shadow(color, 0.12f), rng(0.95f, 1.05f)), high = lift(tone(color, 1.12f), 0.08f + 0.1f * t);
      if (dot(top, up) < 0) top = top * -1.f;
      leaf(out, line[k] + dir * (w * 0.4f), out_, across_, top, l, w, unit(top + V(0, 0.4f, 0)), low, high, 0.16f, true);
    }
  }
  V dir = unit(line[n - 1] - line[n - 2]), side = unit(cross(dir, V(0, 1, 0)));
  leaf(out, line[n - 1], dir, side, cross(side, dir), wide * 0.55f, wide * 0.2f, V(0, 1, 0), color, lift(color, 0.2f), 0.2f, true);
}
static void skirt(Solid &out, const Part &p, Rng &rng) { // a layer of a fir: a cone with a ragged, hanging edge
  int teeth = int(p.num(1, 11));
  float droop = p.num(2, 0.35f), R = p.h.x, H = p.h.y, spin = rng(0, 6.28f);
  V c = p.color;
  int top = out.put(p.out(V(0, H, 0)), V(0, 1, 0), lift(tone(c, 1.12f), 0.05f));
  int n = teeth * 2, first = out.v.size();
  vector<float> far(n);
  for (int k = 0; k < n; k++) far[k] = k % 2 ? rng(0.7f, 0.78f) : rng(0.95f, 1.1f);
  const float ring[4] = {0.36f, 0.7f, 1, 0.55f};
  for (int j = 0; j < 4; j++)
    for (int k = 0; k < n; k++) {
      float t = k * float(M_PI) * 2 / n + spin, f = 1 + (far[k] - 1) * (j == 0 ? 0.15f : j == 1 ? 0.6f : 1);
      float r = R * ring[j] * f, y = j == 3 ? -H * 0.35f : H * (1 - 1.55f * ring[j] * (0.75f + 0.25f * ring[j])) - (j == 2 ? R * droop * 0.5f * (k % 2 ? 0.2f : 1) : 0);
      V o(std::cos(t), 0, std::sin(t));
      V nn = j == 3 ? unit(V(o.x * 0.3f, -1, o.z * 0.3f)) : unit(V(o.x, 0.75f + (k % 2 ? 0.25f : 0), o.z));
      float shade = j == 3 ? 0.5f : j == 2 ? (k % 2 ? 0.86f : 1.16f) : j == 1 ? (k % 2 ? 0.88f : 1.02f) : 1.02f;
      out.put(p.out(o * r + V(0, y, 0)), unit(p.turn(nn)), j == 3 ? shadow(c, 0.5f) : tone(c, shade * rng(0.97f, 1.03f)));
    }
  for (int k = 0; k < n; k++) {
    int o = (k + 1) % n;
    out.tri(top, first + o, first + k);
    for (int j = 0; j < 3; j++) out.quad(first + j * n + k, first + j * n + o, first + (j + 1) * n + o, first + (j + 1) * n + k);
  }
}
static void blades(Solid &out, const Part &p, Rng &rng) {
  int n = int(p.num(1, 9));
  float R = max(p.h.x, p.h.z), H = p.h.y * 2;
  for (int k = 0; k < n; k++) {
    float t = k * 2.4f + rng(-0.4f, 0.4f), lean = rng(0.15f, 0.75f), h = H * rng(0.6f, 1.1f), w = R * rng(0.2f, 0.32f);
    V o(std::cos(t), 0, std::sin(t)), s(-o.z, 0, o.x), foot = o * (R * rng(0, 0.35f)) + V(0, -p.h.y, 0);
    V mid = foot + V(0, h * 0.55f, 0) + o * (lean * h * 0.25f), tip = foot + V(0, h, 0) + o * (lean * h * 0.75f);
    V low = shadow(p.color, 0.35f), high = lift(tone(p.color, rng(1.05f, 1.2f)), 0.1f), nn = unit(o * 0.35f + V(0, 1, 0));
    auto put = [&](V q, V c) { return out.put(p.out(q), unit(p.turn(nn)), c); };
    for (int side = 0; side < 2; side++) {
      int a = put(foot - s * w, low), b = put(foot + s * w, low), c = put(mid - s * (w * 0.8f), mix(low, high, 0.6f)), d = put(mid + s * (w * 0.8f), mix(low, high, 0.6f)), e = put(tip, high);
      if (side) {
        std::swap(a, b);
        std::swap(c, d);
      }
      out.quad(a, b, d, c);
      out.tri(c, d, e);
    }
  }
}
static void flower(Solid &out, const Part &p, Rng &rng) {
  int n = int(p.num(1, 5));
  V heart = p.form.size() > 2 ? hex(p.form[2]) : V(1, 0.84f, 0.3f), green(0.33f, 0.66f, 0.33f);
  float R = p.h.x, H = p.h.y;
  auto P = [&](V q) { return p.out(q); };
  auto N = [&](V q) { return unit(p.turn(q)); };
  V top(0, H * 0.72f, 0);
  int base = out.v.size();
  for (int k = 0; k < 3; k++) {
    V o(std::cos(k * 2.094f), 0, std::sin(k * 2.094f));
    out.put(P(o * (R * 0.09f) + V(0, -H, 0)), N(o), shadow(green, 0.3f));
    out.put(P(o * (R * 0.07f) + top), N(o), green);
  }
  for (int k = 0; k < 3; k++) out.quad(base + k * 2, base + k * 2 + 1, base + (k + 1) % 3 * 2 + 1, base + (k + 1) % 3 * 2);
  for (int s = -1; s <= 1; s += 2) {
    V dir = unit(V(s * 0.9f, 0.55f, rng(-0.5f, 0.5f)));
    V side = unit(cross(dir, V(0, 1, 0)));
    leaf(out, P(V(0, -H * (0.35f + 0.2f * s), 0)), N(dir), N(side), N(cross(side, dir)), R * 1.05f, R * 0.42f, N(V(0, 1, 0)), shadow(green, 0.2f), lift(green, 0.12f), 0.2f, true);
  }
  float spin = rng(0, 6.28f), cup = rng(0.1f, 0.35f);
  for (int k = 0; k < n; k++) {
    float t = spin + k * 6.2832f / n;
    V dir = unit(V(std::cos(t), cup, std::sin(t))), side(-std::sin(t), 0, std::cos(t));
    V c = tone(p.color, k % 2 ? 0.96f : 1.02f);
    leaf(out, P(top + dir * (R * 0.1f)), N(dir), N(side), N(cross(side, dir) * (cross(side, dir).y < 0 ? -1.f : 1.f)), R * 0.95f, R * 6.2f / n, N(V(dir.x * 0.4f, 1, dir.z * 0.4f)), shadow(c, 0.22f), lift(c, 0.14f), 0.1f, true);
  }
  int m = out.put(P(top + V(0, R * 0.3f, 0)), N(V(0, 1, 0)), lift(heart, 0.25f)), rim = out.v.size();
  for (int k = 0; k < 7; k++) {
    V o(std::cos(k * 0.8976f), 0.35f, std::sin(k * 0.8976f));
    out.put(P(top + V(o.x * R * 0.3f, R * 0.08f, o.z * R * 0.3f)), N(o), tone(heart, 0.86f));
  }
  for (int k = 0; k < 7; k++) out.tri(m, rim + (k + 1) % 7, rim + k);
}
static void cover(Solid &out, const Part &p, Rng &rng) { // clover, moss and tiny blossoms
  int n = int(p.num(1, 40));
  V bloom = p.form.size() > 2 ? hex(p.form[2]) : V(1, 1, 1);
  for (int k = 0; k < n; k++) {
    float t = k * 2.39996f, r = std::sqrt((k + 0.5f) / n) * rng(0.9f, 1.06f), s = rng(0.34f, 0.62f) * (1.15f - r * 0.4f);
    V at = p.out(V(std::cos(t) * r * p.h.x, p.h.y * 0.4f, std::sin(t) * r * p.h.z));
    bool pretty = rng(0, 1) < 0.16f;
    int leaves = pretty ? 5 : 3;
    V c = pretty ? bloom : tone(p.color, rng(0.88f, 1.1f));
    float spin = rng(0, 6.28f), up = pretty ? 0.32f : rng(0.08f, 0.2f);
    for (int q = 0; q < leaves; q++) {
      float a = spin + q * 6.2832f / leaves;
      V dir = unit(V(std::cos(a), pretty ? 0.4f : 0.5f, std::sin(a))), side(-std::sin(a), 0, std::cos(a));
      leaf(out, at + V(0, up, 0), dir, side, V(0, 1, 0), pretty ? s * 0.62f : s, pretty ? s * 0.5f : s * 0.85f, V(dir.x * 0.3f, 1, dir.z * 0.3f), shadow(c, 0.25f), lift(c, 0.12f), 0.3f, false);
    }
  }
}

// ---- built things -----------------------------------------------------------------------------------------------
typedef std::function<V(float, float, float, V &)> Wall; // along, up, out → point and normal
// raised stones or boards on a surface `wide` × `high`
static void courses(Solid &out, const Wall &at, float wide, float high, float rowHigh, float stone, float deep, V color, Rng &rng, bool round, bool boards = false) {
  int rows = max(1, int(high / rowHigh + 0.5f));
  float h = high / rows;
  for (int r = 0; r < rows; r++) {
    int n = max(round ? 5 : 1, int(wide / stone + 0.5f));
    float w = wide / n, shift = round ? (r % 2) * 0.5f * w + rng(-0.1f, 0.1f) * w : 0;
    vector<float> ends;
    if (round || n < 2)
      for (int k = 0; k <= n; k++) ends.push_back(k * w + shift);
    else { // staggered
      ends.push_back(0);
      for (int k = 0; k < n; k++) {
        float x = (k + (r % 2 ? 0.5f : 1)) * w + rng(-0.12f, 0.12f) * w;
        if (x > w * 0.3f && x < wide - w * 0.3f) ends.push_back(x);
      }
      ends.push_back(wide);
    }
    for (size_t k = 0; k + 1 < ends.size(); k++) {
      float gap = min(boards ? 0.035f : 0.07f, h * 0.12f), d = deep * rng(0.65f, 1.2f), slope = min(deep * 1.1f, h * 0.2f);
      float u0 = ends[k] + gap, u1 = ends[k + 1] - gap, v0 = r * h + gap, v1 = (r + 1) * h - gap;
      if (u1 - u0 < slope * 2.4f) continue;
      V c = tone(color, 1 + rng(-1, 1) * (boards ? 0.08f : 0.1f));
      if (!boards && rng(0, 1) < 0.12f) c = tone(c, 0.84f);
      V n;
      int cuts = round ? max(1, int((u1 - u0) / 1.6f)) : 1;
      for (int s = 0; s < cuts; s++) {
        float a0 = u0 + (u1 - u0) * s / cuts, a1 = u0 + (u1 - u0) * (s + 1) / cuts;
        float i0 = s == 0 ? a0 + slope : a0, i1 = s + 1 == cuts ? a1 - slope : a1;
        const float uv[8][3] = {{a0, v0, 0}, {a1, v0, 0}, {a1, v1, 0}, {a0, v1, 0}, {i0, v0 + slope, d}, {i1, v0 + slope, d}, {i1, v1 - slope, d}, {i0, v1 - slope, d}};
        V q[8], m[8];
        for (int e = 0; e < 8; e++) q[e] = at(uv[e][0], uv[e][1], uv[e][2], m[e]);
        int f[4];
        for (int e = 0; e < 4; e++) f[e] = out.put(q[4 + e], m[4 + e], tone(c, e < 2 ? 0.96f : 1.05f));
        out.quad(f[0], f[1], f[2], f[3]);
        for (int e = 0; e < 4; e++) {
          if ((e == 1 && s + 1 < cuts) || (e == 3 && s > 0)) continue;
          int o = (e + 1) % 4;
          V g = unit(cross(q[o] - q[e], q[4 + e] - q[e]));
          if (dot(g, m[e]) < 0) g = g * -1.f;
          V nn = unit(g + m[e] * 0.6f), cc = e == 2 ? lift(tone(c, 1.15f), 0.06f) : e == 0 ? tone(c, 0.72f) : tone(c, 0.92f);
          int a = out.put(q[e], nn, tone(cc, 0.8f)), b = out.put(q[o], nn, tone(cc, 0.8f)), x = out.put(q[4 + o], nn, cc), y = out.put(q[4 + e], nn, cc);
          out.quad(a, b, x, y);
        }
      }
    }
  }
}
static void side(Solid &out, const Part &p, int axis, float sign, bool turn, float rowHigh, float stone, float deep, V color, Rng &rng, bool boards) { // one face of a block
  int a = (axis + 1) % 3, b = (axis + 2) % 3;
  if (a == 1 || (axis == 1 && p.h[a] < p.h[b])) std::swap(a, b); // rows lie flat
  if (turn) std::swap(a, b);
  float w = p.h[a] * 2, h = p.h[b] * 2;
  V normal;
  normal[axis] = sign;
  Wall at = [=, &p](float u, float v, float d, V &n) {
    V q;
    q[axis] = sign * (p.h[axis] - 0.02f + d);
    q[a] = u - p.h[a];
    q[b] = v - p.h[b];
    n = p.turn(normal);
    return p.out(q);
  };
  Solid s;
  courses(s, at, w, h, rowHigh, stone, deep, color, rng, false, boards);
  for (size_t k = 0; k < s.i.size(); k += 3) {
    Dot &x = s.v[s.i[k]], &y = s.v[s.i[k + 1]], &z = s.v[s.i[k + 2]];
    if (dot(cross(y.p - x.p, z.p - x.p), x.n + y.n + z.n) < 0) std::swap(s.i[k + 1], s.i[k + 2]);
  }
  out.add(s);
}
static void planks(Solid &out, const Part &p, int along, Rng &rng) { // a block out of boards
  int thin = p.h.x <= p.h.y && p.h.x <= p.h.z ? 0 : p.h.y <= p.h.z ? 1 : 2;
  if (thin == along) thin = (along + 1) % 3;
  int over = 3 - along - thin;
  float wide = p.h[over] * 2;
  int n = max(1, int(wide / clamp(p.h[along] * 0.42f, 0.8f, 1.7f) + 0.5f));
  for (int k = 0; k < n; k++) {
    Part b = p;
    float w = wide / n;
    b.h[over] = w * 0.5f - min(0.045f, w * 0.05f);
    b.h[thin] = p.h[thin] * (n > 1 ? rng(0.93f, 1.03f) : 1);
    b.h[along] = p.h[along] - (n > 1 ? rng(0, 0.05f) * min(1.f, p.h[along] * 0.3f) : 0);
    V o;
    o[over] = -p.h[over] + (k + 0.5f) * w;
    b.t = p.out(o);
    vector<Plane> cut = box(b.h);
    for (Plane &q : cut) q.n = unit(q.n + V(rng(-1, 1), rng(-1, 1), rng(-1, 1)) * 0.012f);
    Wear wear;
    wear.bevel = min(b.thin() * 0.32f, 0.11f);
    wear.grain = 0.5f;
    wear.along = along;
    wear.vary = 0.04f;
    wear.edge = 1.2f;
    carve(out, hull(cut, p.h.x + p.h.y + p.h.z), b, tone(p.color, 1 + rng(-0.1f, 0.08f)), rng, wear);
  }
}
static void tiles(Solid &out, const Part &p, Rng &rng) { // rounded tiles; each row lies on the one below it
  int rows = int(p.num(1, 4)), cols = int(p.num(2, 8));
  float dir = p.num(3, 1), L = p.h.x * 2 / rows, W = p.h.z * 2 / cols;
  Wear under;
  under.bevel = 0.04f;
  carve(out, hull(box(V(p.h.x * 0.99f, p.h.y, p.h.z * 0.985f)), p.h.x + p.h.y + p.h.z), p, shadow(p.color, 0.5f), rng, under);
  for (int r = 0; r < rows; r++)
    for (int c = 0; c <= cols; c++) {
      float shift = r % 2 ? 0.5f : 0, z0 = clamp((c - shift) * W - p.h.z, -p.h.z, p.h.z), z1 = clamp((c + 1 - shift) * W - p.h.z, -p.h.z, p.h.z);
      if (z1 - z0 < W * 0.2f) continue;
      float x1 = dir * (-p.h.x + r * L), x0 = dir * (-p.h.x + (r + 1) * L + L * 0.25f); // x1 is the lower end
      float zm = (z0 + z1) / 2, w = (z1 - z0) * 0.47f, y = p.h.y;
      V col = tone(p.color, 1 + rng(-0.1f, 0.1f));
      const int N = 3;
      int top[N + 2], low[N + 2];
      auto P = [&](float x, float yy, float z, V n, V cc) { return out.put(p.out(V(x, yy, z)), unit(p.turn(n)), cc); };
      float thick = min(0.34f, p.h.y * 0.9f), jut = rng(-0.06f, 0.06f) * L;
      int a = P(x0, y + 0.02f, zm - w, V(-dir * 0.1f, 1, -0.3f), tone(col, 0.82f)), b = P(x0, y + 0.02f, zm + w, V(-dir * 0.1f, 1, 0.3f), tone(col, 0.82f));
      int m = P((x0 + x1) / 2, y + thick * 0.75f, zm, V(-dir * 0.15f, 1, 0), tone(col, 1));
      for (int k = 0; k < N + 2; k++) {
        float t = float(k) / (N + 1) * float(M_PI), zz = zm - std::cos(t) * w, out_ = std::sin(t) * L * 0.2f;
        V nn(-dir * 0.55f, 1, -std::cos(t) * 0.45f);
        top[k] = P(x1 - dir * (out_ + jut), y + thick, zz, nn, lift(tone(col, 1.12f), 0.05f));
        low[k] = P(x1 - dir * (out_ + jut), y - 0.06f, zz, V(-dir, -0.1f, -std::cos(t) * 0.8f), tone(col, 0.6f));
      }
      vector<int> loop = {a};
      for (int k = 0; k < N + 2; k++) loop.push_back(top[k]);
      loop.push_back(b);
      for (size_t k = 0; k < loop.size(); k++) out.tri(m, loop[k], loop[(k + 1) % loop.size()]);
      for (int k = 0; k + 1 < N + 2; k++) out.quad(top[k], low[k], low[k + 1], top[k + 1]);
      int s0 = P(x0, y - 0.05f, zm - w, V(0, 0, -1), tone(col, 0.6f)), s1 = P(x0, y - 0.05f, zm + w, V(0, 0, 1), tone(col, 0.6f));
      out.quad(a, s0, low[0], top[0]);
      out.quad(b, top[N + 1], low[N + 1], s1);
    }
}
static void gem(Solid &out, const Part &p, Rng &rng) { // a crystal: six sides, a slanted point
  float R = p.h.x * 1.12f, H = p.h.y * 2, tip = min(H * 0.34f, R * 2.4f), spin = rng(0, 6.28f);
  V base(0, -p.h.y, 0);
  vector<Plane> cut = {{V(0, -1, 0), p.h.y}};
  int n = rng(0, 1) < 0.3f ? 5 : 6;
  for (int k = 0; k < n; k++) {
    float t = spin + k * 6.2832f / n + rng(-0.12f, 0.12f), r = R * rng(0.84f, 1.02f);
    V o(std::cos(t), 0, std::sin(t));
    V s = unit(o + V(0, -0.07f, 0));
    cut.push_back({s, r + s.y * 0});
    V q = unit(o * (tip * rng(0.85f, 1.25f)) + V(0, R, 0));
    cut.push_back({q, dot(q, V(o.x * r, p.h.y + p.h.x * 0.5f - tip * rng(0.75f, 1), o.z * r))});
  }
  Solid s;
  Wear w;
  w.bevel = R * 0.07f;
  w.vary = 0.1f;
  w.edge = 1.3f;
  carve(s, hull(cut, p.h.x + p.h.y + p.h.z), p, p.color, rng, w);
  for (Dot &d : s.v) {
    float up = clamp((p.in(d.p).y + p.h.y) / H, 0, 1);
    V dark = shadow(d.c, 0.45f), pale = lift(tone(d.c, 1.15f), 0.3f);
    d.c = up < 0.55f ? mix(dark, d.c, up / 0.55f) : mix(d.c, pale, (up - 0.55f) / 0.45f);
  }
  out.add(s);
}
static void flags(Solid &out, const Part &p, Rng &rng) { // crazy paving
  int n = int(p.num(1, 3));
  vector<V> seed;
  bool longX = p.h.x > p.h.z;
  for (int k = 0; k < n; k++) {
    float a = (k + 0.5f) / n * 2 - 1 + rng(-0.22f, 0.22f) / n, b = rng(-0.45f, 0.45f) * (n > 1 ? 1 : 0) * (k % 2 ? 1 : -1);
    seed.push_back(longX ? V(a * p.h.x, 0, b * p.h.z) : V(b * p.h.x, 0, a * p.h.z));
  }
  for (int k = 0; k < n; k++) {
    vector<Plane> cut = box(p.h);
    for (int s = 0; s < 4; s++) { // round corners
      V o(s & 1 ? 1 : -1, 0, s & 2 ? 1 : -1);
      V q = unit(V(o.x * p.h.z, 0, o.z * p.h.x) + o * p.thin());
      cut.push_back({q, (std::fabs(q.x) * p.h.x + std::fabs(q.z) * p.h.z) - min(p.h.x, p.h.z) * rng(0.12f, 0.4f)});
    }
    for (int j = 0; j < n; j++) {
      if (j == k) continue;
      V d = seed[j] - seed[k];
      float l = len(d);
      cut.push_back({d * (1 / l), dot(d * (1 / l), (seed[j] + seed[k]) * 0.5f) - 0.09f});
    }
    for (Plane &q : cut)
      if (std::fabs(q.n.y) < 0.5f) q.n = unit(q.n + V(0, 0.18f, 0));
      else if (q.n.y > 0.5f) q.n = unit(q.n + V(rng(-1, 1), 0, rng(-1, 1)) * 0.03f);
    Wear w;
    w.bevel = min(0.16f, p.h.y * 0.5f);
    w.edge = 1.16f;
    carve(out, hull(cut, p.h.x + p.h.y + p.h.z), p, tone(p.color, 1 + rng(-0.1f, 0.1f)), rng, w);
  }
}
static void plate(Solid &out, const Part &p, Rng &rng) { // metal: frames with sunken fields and rivets
  Wear w;
  w.bevel = min(p.thin() * 0.22f, 0.16f);
  w.edge = 1.3f;
  w.vary = 0.02f;
  carve(out, hull(box(p.h), p.h.x + p.h.y + p.h.z), p, p.color, rng, w);
  for (int axis = 0; axis < 3; axis++) {
    int a = (axis + 1) % 3, b = (axis + 2) % 3;
    if (min(p.h[a], p.h[b]) < 0.75f) continue;
    if (p.h[a] < p.h[b]) std::swap(a, b);
    int fields = int(clamp(p.h[a] / p.h[b] + 0.3f, 1, 6));
    for (int s = -1; s <= 1; s += 2)
      for (int f = 0; f < fields; f++) {
        float m = min(p.h[b] * 0.2f, 0.6f), len_ = p.h[a] * 2 / fields, a0 = -p.h[a] + f * len_ + m, a1 = -p.h[a] + (f + 1) * len_ - m, b0 = -p.h[b] + m, b1 = p.h[b] - m, e = min(m * 0.45f, 0.2f);
        V n;
        n[axis] = s;
        auto put = [&](float u, float v, float d, V nn, float k) {
          V q;
          q[axis] = s * (p.h[axis] + d);
          q[a] = u;
          q[b] = v;
          return out.put(p.out(q), unit(p.turn(nn)), tone(p.color, k));
        };
        float us[4] = {a0, a1, a1, a0}, vs[4] = {b0, b0, b1, b1}, ui[4] = {a0 + e, a1 - e, a1 - e, a0 + e}, vi[4] = {b0 + e, b0 + e, b1 - e, b1 - e};
        int in[4];
        for (int k = 0; k < 4; k++) in[k] = put(ui[k], vi[k], 0.012f, n, k < 2 ? 0.74f : 0.86f);
        bool turn = dot(cross(out.v[in[1]].p - out.v[in[0]].p, out.v[in[2]].p - out.v[in[0]].p), p.turn(n)) < 0;
        auto quad = [&](int x, int y, int z, int o) {
          if (turn)
            out.quad(x, o, z, y);
          else
            out.quad(x, y, z, o);
        };
        quad(in[0], in[1], in[2], in[3]);
        for (int k = 0; k < 4; k++) {
          int o = (k + 1) % 4;
          V g;
          g[a] = (k == 1) - (k == 3);
          g[b] = (k == 2) - (k == 0);
          V nn = n - g * 0.8f;
          float shade = nn.y > 0.2f || (k == 0 && b != 1) ? 1.25f : 0.6f;
          quad(put(us[k], vs[k], 0.01f, nn, shade), put(us[o], vs[o], 0.01f, nn, shade), put(ui[o], vi[o], 0.012f, nn, shade), put(ui[k], vi[k], 0.012f, nn, shade));
        }
        if (m > 0.22f)
          for (int k = 0; k < 4; k++) { // rivets
            float u = (k & 1 ? a1 + m * 0.4f : a0 - m * 0.4f), v = (k & 2 ? b1 + m * 0.4f : b0 - m * 0.4f), r = m * 0.24f;
            int mid = put(u, v, r * 0.6f, n, 1.4f), rim = out.v.size();
            for (int q = 0; q < 6; q++) {
              V nn = n;
              nn[a] = std::cos(q * 1.0472f);
              nn[b] = std::sin(q * 1.0472f);
              put(u + nn[a] * r, v + nn[b] * r, 0.01f, nn, 1.0f);
            }
            for (int q = 0; q < 6; q++)
              if (turn)
                out.tri(mid, rim + (q + 1) % 6, rim + q);
              else
                out.tri(mid, rim + q, rim + (q + 1) % 6);
          }
      }
  }
}
static void cloth(Solid &out, const Part &p, Rng &rng) {
  int thin = p.h.x <= p.h.y && p.h.x <= p.h.z ? 0 : p.h.y <= p.h.z ? 1 : 2, up = thin == 1 ? 2 : 1, over = 3 - thin - up;
  float waves = p.num(1, 2.5f), amp = min(p.h[over] * 0.09f, 0.4f), phase = rng(0, 6.28f);
  int nx = int(clamp(waves * 6, 4, 24)), ny = waves < 1.2f ? 3 : 6;
  for (int s = -1; s <= 1; s += 2) {
    int base = out.v.size();
    for (int y = 0; y <= ny; y++)
      for (int x = 0; x <= nx; x++) {
        float u = float(x) / nx * 2 - 1, v = float(y) / ny * 2 - 1, fall = 0.25f + 0.75f * (1 - v) * 0.5f, a = u * float(M_PI) * waves + phase + v * 0.5f;
        V q, n;
        q[over] = u * p.h[over];
        q[up] = v * p.h[up];
        q[thin] = s * p.h[thin] + amp * fall * std::sin(a);
        n[thin] = s;
        n[over] = -s * amp * fall * std::cos(a) * float(M_PI) * waves / p.h[over];
        out.put(p.out(q), unit(p.turn(n)), tone(p.color, 1 + 0.12f * s * std::sin(a) * fall + 0.05f * v));
      }
    for (int y = 0; y < ny; y++)
      for (int x = 0; x < nx; x++) {
        int a = base + y * (nx + 1) + x, b = a + 1, c = b + nx + 1, d = a + nx + 1;
        if (dot(cross(out.v[b].p - out.v[a].p, out.v[c].p - out.v[a].p), out.v[a].n) > 0)
          out.quad(a, b, c, d);
        else
          out.quad(d, c, b, a);
      }
  }
}
static void ship(Solid &out, const Part &p, Rng &rng) {
  const int along = 17, strakes = 6;
  bool striped = p.form.size() > 2 && p.form[2] != "-";
  V stripe = striped ? hex(p.form[2]) : p.color;
  V h = p.h;
  auto wide = [&](float u) { return u < 0 ? std::pow(max(0.f, 1 - std::pow(-u, 2.3f)), 0.75f) : 1 - 0.38f * std::pow(u, 2.6f); };
  auto rail = [&](float u) { return h.y * (0.52f + 0.48f * std::pow(std::fabs(u), 2.4f) * (u < 0 ? 1 : 0.62f)); };
  auto skin = [&](float u, float v, float in) { // v: 0 keel … 1 rail
    float w = max(wide(u) * h.x - in, 0.02f), top = rail(u), keel = -h.y * (1 - 0.55f * std::pow(std::fabs(u), 3.f)) + in;
    return V(w * std::pow(std::sin(v * 1.5708f), 0.72f), keel + (top - keel) * (1 - std::pow(max(std::cos(v * 1.5708f), 0.f), 0.9f)), u * (h.z - in * 0.6f) + (u < 0 ? -(1 - v) * -0.10f : 0) * h.z * u * u);
  };
  for (int side = -1; side <= 1; side += 2)
    for (int inside = 0; inside < 2; inside++)
      for (int s = 0; s < strakes; s++) { // every plank a little lighter or darker, its lower edge in shadow
        V c = tone(p.color, (inside ? 0.8f : 1) * (1 + rng(-0.08f, 0.08f)));
        if (s >= strakes - 2 && !inside && striped) c = tone(s == strakes - 1 ? stripe : lift(stripe, 0.85f), 1 + rng(-0.03f, 0.03f));
        int base = out.v.size();
        float a = float(s) / strakes, b = float(s + 1) / strakes;
        for (int k = 0; k <= along; k++)
          for (int e = 0; e < 3; e++) {
            float u = float(k) / along * 2 - 1, v = e == 0 ? max(a - (inside ? 0.f : 0.03f), 0.f) : e == 1 ? a + (b - a) * 0.16f : b, lap = inside ? 0.34f : (e == 0 ? 0.13f : e == 1 ? -0.07f : 0.03f);
            V q = skin(u, v, lap), qu = skin(min(u + 0.04f, 1.f), v, lap) - skin(max(u - 0.04f, -1.f), v, lap), qv = skin(u, min(v + 0.05f, 1.f), lap) - skin(u, max(v - 0.05f, 0.f), lap);
            V n = unit(cross(qv, qu));
            if (n.x < 0) n = n * -1.f;
            q.x *= side;
            n.x *= side;
            if (inside) n = n * -1.f;
            out.put(p.out(q), unit(p.turn(n)), tone(c, e == 0 ? 0.62f : e == 1 ? 0.95f : 1.06f));
          }
        for (int k = 0; k < along; k++)
          for (int e = 0; e < 2; e++) {
            int i = base + k * 3 + e;
            if ((side > 0) != (inside == 1))
              out.quad(i, i + 1, i + 4, i + 3);
            else
              out.quad(i, i + 3, i + 4, i + 1);
          }
      }
  // the stern board, the rail, the stem and three ribs of seats
  auto block = [&](V at, V half, V color) {
    Part b = p;
    b.t = p.out(at);
    b.h = half;
    Wear w;
    w.bevel = min(b.thin() * 0.3f, 0.12f);
    carve(out, hull(box(half), half.x + half.y + half.z), b, color, rng, w);
  };
  for (int side = -1; side <= 1; side += 2) {
    vector<V> line;
    vector<float> r;
    for (int k = 0; k <= along; k++) {
      V a = skin(float(k) / along * 2 - 1, 1, 0.12f);
      line.push_back(p.out(V(a.x * side, a.y, a.z)));
      r.push_back(min(h.x * 0.07f, 0.3f));
    }
    limb(out, line, r, 6, 0, lift(tone(p.color, 1.25f), 0.15f), false, false, rng);
  }
  V tail = skin(1, 1, 0);
  vector<Plane> board = box(V(tail.x * 0.98f, (tail.y + h.y) / 2, 0.22f));
  for (int s = -1; s <= 1; s += 2) board.push_back({unit(V(s * 1.f, -0.75f, 0)), tail.x * 0.62f});
  Part b = p;
  b.t = p.out(V(0, (tail.y - h.y) / 2 + h.y * 0.2f, h.z * 0.985f));
  Wear w;
  w.bevel = 0.08f;
  carve(out, hull(board, h.x + h.y), b, tone(p.color, 0.86f), rng, w);
  V bow = skin(-1, 1, 0);
  limb(out, {p.out(V(0, -h.y * 0.5f, -h.z * 0.93f)), p.out(V(0, 0, -h.z * 0.99f)), p.out(V(0, bow.y + h.y * 0.42f, -h.z * 1.03f))}, {h.x * 0.06f, h.x * 0.08f, h.x * 0.1f}, 6, 0, tone(p.color, 0.8f), false, false, rng);
  int seats = int(p.num(1, 3));
  for (int k = 0; k < seats; k++) {
    float u = 0.45f - k * 0.45f;
    V a = skin(u, 0.86f, 0.3f);
    block(V(0, a.y, a.z), V(a.x, 0.12f, h.z * 0.055f), lift(tone(p.color, 1.2f), 0.12f));
  }
}
static void sail(Solid &out, const Part &p, Rng &rng) {
  vector<V> at = points(p.form.size() > 3 ? p.form[3] : "");
  if (at.size() < 3) return;
  bool corner = at.size() == 3;
  if (corner) at.push_back(at[2]);
  float belly = p.num(1, 0.6f);
  bool striped = p.form[2] != "-";
  V other = striped ? hex(p.form[2]) : p.color;
  V dir = unit(cross(at[1] - at[0], at[2] - at[0]));
  if (dir.z < 0) dir = dir * -1.f;
  const int nx = 10, bands = 5, ny = bands * 2;
  auto place = [&](float a, float b) {
    V low = mix(at[0], at[1], a), high = mix(at[3], at[2], a);
    float full = std::sin(a * float(M_PI) * 0.94f + 0.1f) * std::pow(std::sin(clamp(b * 0.92f + 0.05f, 0, 1) * float(M_PI)), 0.7f);
    return mix(low, high, b) + dir * (belly * max(full, 0.f) * (corner ? 1 - b * 0.5f : 1));
  };
  for (int s = -1; s <= 1; s += 2)
    for (int band = 0; band < bands; band++) {
      V c = tone(band % 2 ? other : p.color, 1 + rng(-0.02f, 0.02f));
      int base = out.v.size();
      for (int y = 0; y <= 2; y++)
        for (int x = 0; x <= nx; x++) {
          float a = float(x) / nx, b = (band + y / 2.f) / bands, bb = min(b, 0.93f);
          V m = unit(cross(place(min(a + 0.03f, 1.f), bb) - place(max(a - 0.03f, 0.f), bb), place(a, min(bb + 0.03f, 1.f)) - place(a, max(bb - 0.03f, 0.f))));
          if (dot(m, dir) * s < 0) m = m * -1.f;
          float seam = y != 1 ? 0.9f : 1.03f, edge = x == 0 || x == nx ? 0.86f : 1;
          out.put(p.out(place(a, b) + dir * (s * 0.04f)), unit(p.turn(m)), tone(c, seam * edge * (s < 0 ? 1 : 0.93f)));
        }
      for (int y = 0; y < 2; y++)
        for (int x = 0; x < nx; x++) {
          int i = base + y * (nx + 1) + x, j = i + nx + 1;
          V f = cross(out.v[i + 1].p - out.v[i].p, out.v[j].p - out.v[i].p);
          bool same = dot(f, out.v[i].n) > 0;
          bool tip = corner && band == bands - 1 && y == 1;
          if (same) {
            out.tri(i, i + 1, j);
            if (!tip) out.tri(i + 1, j + 1, j);
          } else {
            out.tri(i, j, i + 1);
            if (!tip) out.tri(i + 1, j, j + 1);
          }
        }
    }
  limb(out, {p.out(at[0]), p.out(at[1])}, {0.07f, 0.07f}, 5, 0, tone(p.color, 0.72f), false, false, rng);
}
static void flat(Solid &out, const Part &p, const vector<V> &outline, float bevel, Rng &rng) { // cut out of a board
  int n = outline.size();
  float sum = 0;
  for (int k = 0; k < n; k++) sum += outline[k].x * outline[(k + 1) % n].y - outline[(k + 1) % n].x * outline[k].y;
  vector<V> o = outline;
  if (sum < 0) std::reverse(o.begin(), o.end()); // counter-clockwise seen from +Z
  vector<V> in(n), dir(n);
  for (int k = 0; k < n; k++) {
    V a = unit(o[k] - o[(k + n - 1) % n]), b = unit(o[(k + 1) % n] - o[k]);
    V na(a.y, -a.x, 0), nb(b.y, -b.x, 0), m = unit(na + nb);
    dir[k] = m;
    in[k] = o[k] - m * (bevel / max(0.35f, dot(m, na)));
  }
  V rim = lift(tone(p.color, 1.18f), 0.08f);
  for (int s = -1; s <= 1; s += 2) {
    V nn(0, 0, s);
    int face = out.v.size();
    for (V q : in) out.put(p.out(V(q.x, q.y, s * p.h.z)), unit(p.turn(nn)), tone(p.color, 1 + 0.05f * clamp(q.y / max(p.h.y, 0.1f), -1, 1)));
    // ears are cut off one by one
    vector<int> left(n);
    for (int k = 0; k < n; k++) left[k] = k;
    int guard = 0;
    while (left.size() > 2 && guard++ < 4000) {
      bool found = false;
      for (size_t k = 0; k < left.size() && !found; k++) {
        int a = left[(k + left.size() - 1) % left.size()], b = left[k], c = left[(k + 1) % left.size()];
        V A = in[a], B = in[b], C = in[c];
        if (cross(B - A, C - B).z <= 1e-7f) continue;
        bool clear = true;
        for (int q : left)
          if (q != a && q != b && q != c && cross(B - A, in[q] - A).z > 0 && cross(C - B, in[q] - B).z > 0 && cross(A - C, in[q] - C).z > 0) clear = false;
        if (!clear) continue;
        if (s > 0)
          out.tri(face + a, face + b, face + c);
        else
          out.tri(face + a, face + c, face + b);
        left.erase(left.begin() + k);
        found = true;
      }
      if (!found) break;
    }
    int e = out.v.size();
    for (int k = 0; k < n; k++) {
      out.put(p.out(V(in[k].x, in[k].y, s * p.h.z)), unit(p.turn(nn + dir[k] * 0.7f)), rim);
      out.put(p.out(V(o[k].x, o[k].y, s * (p.h.z - bevel))), unit(p.turn(nn * 0.7f + dir[k])), rim);
    }
    for (int k = 0; k < n; k++) {
      int a = e + k * 2, b = e + (k + 1) % n * 2;
      if (s > 0)
        out.quad(a, a + 1, b + 1, b);
      else
        out.quad(a, b, b + 1, a + 1);
    }
  }
  for (int k = 0; k < n; k++) {
    int b = (k + 1) % n;
    V d = unit(o[b] - o[k]), nn(d.y, -d.x, 0);
    float z = p.h.z - bevel;
    V c = tone(p.color, 0.9f);
    out.quad(out.put(p.out(V(o[k].x, o[k].y, z)), unit(p.turn(nn)), c), out.put(p.out(V(o[k].x, o[k].y, -z)), unit(p.turn(nn)), c), out.put(p.out(V(o[b].x, o[b].y, -z)), unit(p.turn(nn)), c), out.put(p.out(V(o[b].x, o[b].y, z)), unit(p.turn(nn)), c));
  }
}
static void flame(Solid &out, const Part &p, bool drop) {
  vector<Ring> o;
  const int N = 9;
  for (int k = 0; k <= N; k++) {
    float t = float(k) / N, r = std::sin(std::pow(t, 0.62f) * float(M_PI)) * (1 - 0.42f * t);
    o.push_back({p.h.x * r * 1.15f, -p.h.y + p.h.y * 2.2f * t, 1.f});
  }
  o[0].r = o[N].r = 0;
  size_t from = out.v.size();
  turned(out, p, 1, o, 12, p.color);
  for (size_t k = from; k < out.v.size(); k++) { // it leans and twists
    V q = p.in(out.v[k].p);
    float t = (q.y + p.h.y) / (p.h.y * 2.2f), bend = drop ? 0 : p.h.x * 0.34f;
    q.x += bend * std::sin(t * 4.2f) * t;
    q.z += bend * std::cos(t * 3.4f) * t * 0.8f;
    out.v[k].p = p.out(q);
  }
}

// ---- which part becomes what ------------------------------------------------------------------------------------
struct Layer {
  string material; // Solid, Gloss, Neon or Glass
  V color;
  float clear = 0;
  Solid solid, fine; // fine: leaves and the like, which are never simplified
};
struct Look {
  string key, text;
  vector<Part> parts;
  vector<Layer> layers;
};
static bool is(const string &m, const char *list) { // list: " A B C "
  return strstr(list, (" " + m + " ").c_str()) != nullptr;
}
static Layer &layer(Look &l, const string &material, V color, float clear) {
  for (Layer &q : l.layers)
    if (q.material == material && len(q.color - color) < 0.004f && std::fabs(q.clear - clear) < 0.02f) return q;
  l.layers.push_back({material, color, clear, {}});
  return l.layers.back();
}
static bool plant(const string &f) { return f == "frond" || f == "blades" || f == "flower" || f == "cover" || f == "skirt"; }
static void shape(Solid &out, const Part &p, Rng &rng) {
  const string &m = p.material, f = p.kind();
  V h = p.h;
  float big = max(h.x, max(h.y, h.z)), thin = p.thin();
  bool cutStone = f == "-" && p.shape == 'C' && is(m, " Sandstone Limestone ");
  bool stone = f == "rough" || (!cutStone && f == "-" && is(m, " Slate Basalt Rock Granite Limestone Sandstone CrackedLava Cobblestone Ground Mud Ice Glacier Salt "));
  bool wood = f == "log" || (f == "-" && is(m, " Wood WoodPlanks "));
  if (f == "limb") {
    vector<float> r;
    vector<V> at = points(p.form.size() > 3 ? p.form[3] : "", &r);
    for (V &q : at) q = p.out(q);
    if (at.size() > 1) limb(out, at, r, int(p.num(1, 9)), p.num(2, 0), p.color, is(m, " Wood WoodPlanks "), false, rng);
  } else if (f == "frond")
    frond(out, p, rng);
  else if (f == "skirt")
    skirt(out, p, rng);
  else if (f == "blades")
    blades(out, p, rng);
  else if (f == "flower")
    flower(out, p, rng);
  else if (f == "cover")
    cover(out, p, rng);
  else if (f == "gem")
    gem(out, p, rng);
  else if (f == "flags")
    flags(out, p, rng);
  else if (f == "tiles")
    tiles(out, p, rng);
  else if (f == "hull")
    ship(out, p, rng);
  else if (f == "sail")
    sail(out, p, rng);
  else if (f == "cloth")
    cloth(out, p, rng);
  else if (f == "flame" || f == "drop")
    flame(out, p, f == "drop");
  else if (f == "turn") {
    vector<Ring> o;
    for (V q : points(p.form.size() > 4 ? p.form[4] : "")) o.push_back({q.x, q.y, q.z > 0 ? q.z : 1});
    turned(out, p, p.shape == 'C' ? 0 : 1, o, int(p.num(1, 20)), p.color, int(p.num(2, 0)), p.num(3, 0));
  } else if (f == "cut")
    flat(out, p, points(p.form.size() > 2 ? p.form[2] : ""), p.num(1, 0.1f), rng);
  else if (f == "boards")
    planks(out, p, p.form.size() > 1 && p.form[1] == "y" ? 1 : p.form.size() > 1 && p.form[1] == "z" ? 2 : 0, rng);
  else if (f == "bricks" || (f == "-" && is(m, " Brick Cobblestone ") && min(max(h.x, h.z), h.y) > 0.8f && thin > 0.5f && (p.shape == 'B' || p.shape == 'C'))) {
    float high = p.num(1, 0.95f), wide = p.num(2, 1.9f), deep = p.num(3, 0.14f);
    V mortar = shadow(p.color, 0.34f);
    if (p.shape == 'C') {
      float R = min(h.y, h.z);
      turned(out, p, 0, {{0, -h.x, 1}, {R, -h.x, 1}, {R, h.x, 1}, {0, h.x, 1.7f}}, sidesFor(R), mortar);
      Wall at = [&](float u, float v, float d, V &n) {
        float t = u / R;
        V o(0, std::cos(t), std::sin(t));
        n = p.turn(o);
        return p.out(o * (R - 0.02f + d) + V(v - h.x, 0, 0));
      };
      Solid s;
      courses(s, at, R * 2 * float(M_PI), h.x * 2, high, wide, deep, p.color, rng, true);
      for (size_t k = 0; k < s.i.size(); k += 3) {
        Dot &x = s.v[s.i[k]], &y = s.v[s.i[k + 1]], &z = s.v[s.i[k + 2]];
        if (dot(cross(y.p - x.p, z.p - x.p), x.n + y.n + z.n) < 0) std::swap(s.i[k + 1], s.i[k + 2]);
      }
      out.add(s);
    } else {
      Wear w;
      w.bevel = 0.05f;
      carve(out, hull(box(h), p.h.x + p.h.y + p.h.z), p, mortar, rng, w);
      for (int a = 0; a < 3; a += 2)
        for (int s = -1; s <= 1; s += 2) side(out, p, a, s, false, high, wide, deep, p.color, rng, false);
      if (p.num(4, 1) > 0) side(out, p, 1, 1, false, wide * 0.7f, wide, deep, p.color, rng, false);
    }
  } else if (p.shape == 'E' || p.shape == 'S') {
    if (stone) {
      Wear w;
      w.bevel = thin * 0.09f;
      w.vary = 0.07f;
      carve(out, hull(boulder(h, big > 2 ? 17 : 12, rng), p.h.x + p.h.y + p.h.z), p, p.color, rng, w);
    } else
      ballish(out, p, p.color, max(big / (big < 0.7f ? 9 : m == "Neon" ? 20 : big > 3 ? 44 : big > 1.4f ? 32 : 16), 0.014f), is(m, " Snow Sand ") ? 0.12f : 0, rng);
  } else if (p.shape == 'C') {
    float R = min(h.y, h.z);
    if (wood && R > 0.9f && h.x < R * 2.2f && h.x > R * 0.5f)
      staves(out, p, p.color, rng);
    else if (wood && R < 2.4f)
      limb(out, {p.out(V(-h.x, 0, 0)), p.out(V(h.x, 0, 0))}, {R, R * 0.96f}, int(clamp(R * 6 + 5, 6, 14)), 0, p.color, R > 0.2f, true, rng);
    else if (stone && h.x > R * 0.8f) {
      vector<Plane> cut = {{V(1, 0, 0), h.x}, {V(-1, 0, 0), h.x}};
      int n = int(clamp(R * 5, 6, 12));
      for (int k = 0; k < n; k++) cut.push_back({unit(V(rng(-0.03f, 0.03f), std::cos(k * 6.2832f / n), std::sin(k * 6.2832f / n))), R * rng(0.92f, 1)});
      Wear w;
      w.bevel = R * 0.08f;
      carve(out, hull(cut, p.h.x + p.h.y + p.h.z), p, p.color, rng, w);
    } else {
      float b = min(min(R, h.x) * 0.24f, 0.22f);
      turned(out, p, 0, {{0, -h.x, 0.9f}, {R - b, -h.x, 0.9f}, {R, -h.x + b, 0.96f}, {R, h.x - b, 1.02f}, {R - b, h.x, 1.12f}, {R * 0.6f, h.x, 1}, {0, h.x, 1}}, sidesFor(R), p.color);
    }
  } else { // blocks and wedges
    vector<Plane> cut = p.shape == 'W' ? wedge(h) : box(h);
    Wear w;
    if (wood && p.shape == 'B') {
      int along = h.x >= h.y && h.x >= h.z ? 0 : h.y >= h.z ? 1 : 2;
      planks(out, p, along, rng);
      return;
    }
    if (is(m, " Metal DiamondPlate CorrodedMetal ") && p.shape == 'B') {
      plate(out, p, rng);
      return;
    }
    if (m == "Fabric" && p.shape == 'B' && thin < 0.3f && f == "-") {
      cloth(out, p, rng);
      return;
    }
    if (stone) {
      chip(cut, h, thin > 0.5f ? 4 : 2, 0.4f, rng);
      w.bevel = min(thin * 0.16f, 0.28f);
      w.vary = 0.07f;
    } else {
      w.bevel = min(thin * 0.24f, 0.26f);
      w.vary = 0.015f;
      w.edge = 1.1f;
    }
    carve(out, hull(cut, p.h.x + p.h.y + p.h.z), p, p.color, rng, w);
  }
}

// splits long edges, so that shadows have corners to live in
static void refine(Solid &s, float most) {
  for (int round = 0; round < 6; round++) {
    std::map<std::pair<unsigned, unsigned>, int> mid;
    vector<unsigned> next;
    bool any = false;
    auto half = [&](unsigned a, unsigned b) {
      if (len(s.v[a].p - s.v[b].p) <= most) return -1;
      auto key = std::make_pair(min(a, b), max(a, b));
      auto it = mid.find(key);
      if (it != mid.end()) return it->second;
      Dot d{(s.v[a].p + s.v[b].p) * 0.5f, unit(s.v[a].n + s.v[b].n), (s.v[a].c + s.v[b].c) * 0.5f, 1};
      s.v.push_back(d);
      return mid[key] = int(s.v.size()) - 1;
    };
    for (size_t k = 0; k < s.i.size(); k += 3) {
      unsigned a = s.i[k], b = s.i[k + 1], c = s.i[k + 2];
      int ab = half(a, b), bc = half(b, c), ca = half(c, a), n = (ab >= 0) + (bc >= 0) + (ca >= 0);
      auto put = [&](unsigned x, unsigned y, unsigned z) { next.insert(next.end(), {x, y, z}); };
      if (n) any = true;
      if (n == 0) put(a, b, c);
      if (n == 3) {
        put(a, ab, ca);
        put(ab, b, bc);
        put(ca, bc, c);
        put(ab, bc, ca);
      }
      if (n == 1) {
        if (ab >= 0) put(a, ab, c), put(ab, b, c);
        if (bc >= 0) put(b, bc, a), put(bc, c, a);
        if (ca >= 0) put(c, ca, b), put(ca, a, b);
      }
      if (n == 2) {
        if (ab < 0) put(c, ca, bc), put(ca, a, bc), put(a, b, bc);
        if (bc < 0) put(a, ab, ca), put(ab, b, ca), put(b, c, ca);
        if (ca < 0) put(b, bc, ab), put(bc, c, ab), put(c, a, ab);
      }
    }
    s.i = next;
    if (!any) break;
  }
}
static Solid thinner(const Solid &s, float error) { // takes away what nobody sees
  if (s.i.size() < 36) return s;
  vector<unsigned> weld(s.v.size()), idx(s.i.size());
  size_t n = meshopt_generateVertexRemap(&weld[0], &s.i[0], s.i.size(), &s.v[0], s.v.size(), sizeof(Dot));
  vector<Dot> v(n);
  meshopt_remapVertexBuffer(&v[0], &s.v[0], s.v.size(), sizeof(Dot), &weld[0]);
  meshopt_remapIndexBuffer(&idx[0], &s.i[0], s.i.size(), &weld[0]);
  float extent = meshopt_simplifyScale(&v[0].p.x, n, sizeof(Dot)), k = error / extent;
  float weights[7] = {0.9f * k, 0.9f * k, 0.9f * k, 2.4f * k, 2.4f * k, 2.4f * k, 6 * k};
  vector<unsigned> out(idx.size());
  size_t count = meshopt_simplifyWithAttributes(&out[0], &idx[0], idx.size(), &v[0].p.x, n, sizeof(Dot), &v[0].n.x, sizeof(Dot), weights, 7, nullptr, 0, k, 0, nullptr);
  out.resize(count);
  Solid r;
  r.v = v;
  r.i = out;
  return r;
}

static std::atomic<size_t> spent2(0);
static const bool tally_ = std::getenv("TALLY");
static void build(Look &l) {
  Rng rng{hash(l.text)};
  for (int k = 0; k < 4; k++) rng(0, 1);
  vector<const Part *> leaves, cast;
  vector<const Prim *> cover_;
  V lo(1e9, 1e9, 1e9), hi(-1e9, -1e9, -1e9);
  Solid green;
  for (Part &p : l.parts) {
    if (p.kind() == "off") continue;
    lo = vmin(lo, p.lo);
    hi = vmax(hi, p.hi);
    string f = p.kind();
    bool leafy = f == "leaf" || (f == "-" && is(p.material, " LeafyGrass Grass "));
    if (leafy && p.thin() > 0.22f)
      leaves.push_back(&p);
    else if (f != "skip") {
      bool see = p.material == "Glass" || p.clear > 0.05f, neon = p.material == "Neon";
      bool shiny = is(p.material, " Metal DiamondPlate Foil Ice Glacier ") || (f == "gem");
      if (f == "gem" || p.clear > 0.8f) see = neon = false; // invisible parts only say where something grows
      Layer &to = layer(l, neon ? "Neon" : see ? "Glass" : shiny ? "Gloss" : "Solid", neon || see ? p.color : V(1, 1, 1), see || (neon && p.clear > 0.05f) ? max(p.clear, see ? 0.1f : 0.f) : 0);
      Solid s;
      shape(s, p, rng);
      if (neon || see)
        for (Dot &d : s.v) d.c = V(1, 1, 1);
      if (tally_) std::printf("T %s %s %s %zu\n", l.key.c_str(), f.c_str(), p.material.c_str(), s.i.size() / 3);
      (plant(f) ? to.fine : to.solid).add(s);
    }
    bool solid = p.clear < 0.05f && p.material != "Glass";
    if (solid && p.kind() == "-" && !leafy && p.thin() > 0.1f && !(is(p.material, " Slate Basalt Rock Granite Limestone Sandstone CrackedLava "))) cover_.push_back(&p);
  }
  if (!leaves.empty()) {
    foliage(green, leaves, rng);
    if (tally_) std::printf("T %s leaf %zu %zu\n", l.key.c_str(), leaves.size(), green.i.size() / 3);
    layer(l, "Solid", V(1, 1, 1), 0).fine.add(green);
  }
  // soft shadows
  V size = hi - lo;
  float extent = max(size.x, max(size.y, size.z));
  Shade shade;
  vector<const Prim *> all;
  for (Part &p : l.parts)
    if (p.clear < 0.5f && p.material != "Neon" && p.kind() != "cover" && p.kind() != "off" && p.kind() != "hull" && p.kind() != "sail") all.push_back(&p);
  float cell = clamp(extent / 72, 0.06f, 0.8f), reach = clamp(extent * 0.22f, 0.8f, 7);
  shade.ground = lo.y < 0.4f;
  shade.floor = 0;
  shade.build(all, lo, hi, cell, reach);
  for (Layer &q : l.layers) {
    Solid &s = q.solid;
    if (q.material == "Neon" || q.material == "Glass") {
      if (q.material == "Glass")
        for (Dot &d : s.v) d.light = 1;
      s = thinner(s, clamp(extent * 0.001f, 0.004f, 0.06f));
      continue;
    }
    if (s.i.size() < 90000) refine(s, max(extent * 0.1f, 1.3f));
    for (Solid *w : {&s, &q.fine})
      for (Dot &d : w->v) {
        V p = d.p;
        if (shade.ground && p.y < 0.05f) p.y = 0.05f; // what is below the ground is as dark as its edge
        d.light = shade.light(p, d.n);
        d.c = tone(d.c, 1 + 0.05f * d.n.y); // a little sky on top and earth below
      }
    s = thinner(s, clamp(extent * 0.001f, 0.005f, 0.05f));
    // buried triangles
    Mesh hidden;
    vector<unsigned> keep;
    auto deep = [&](V p) {
      for (auto c : cover_)
        if (within(p, c->lo, c->hi, 0) && c->dist(p) < -max(0.12f, c->thin() * 0.2f)) return true;
      return false;
    };
    for (size_t k = 0; k < s.i.size(); k += 3) {
      V a = s.v[s.i[k]].p, b = s.v[s.i[k + 1]].p, c = s.v[s.i[k + 2]].p;
      if (max(a.y, max(b.y, c.y)) < -1.6f && shade.ground && extent < 60 && lo.y > -4) continue;
      if (deep(a) && deep(b) && deep(c) && deep((a + b + c) * (1 / 3.f)) && deep((a + b) * 0.5f) && deep((b + c) * 0.5f) && deep((c + a) * 0.5f)) continue;
      keep.insert(keep.end(), {s.i[k], s.i[k + 1], s.i[k + 2]});
    }
    s.i = keep;
    s.add(q.fine);
    q.fine = Solid();
  }
}

// ---- out into files ---------------------------------------------------------------------------------------------
static void split(const Solid &s, vector<Solid> &out) { // Roblox takes 20,000 triangles and 60,000 corners a mesh
  if (s.i.size() / 3 < 16000) {
    out.push_back(s);
    return;
  }
  V lo(1e9, 1e9, 1e9), hi(-1e9, -1e9, -1e9);
  vector<std::pair<float, size_t>> order;
  for (unsigned k : s.i) {
    lo = vmin(lo, s.v[k].p);
    hi = vmax(hi, s.v[k].p);
  }
  V size = hi - lo;
  int a = size.x > size.y && size.x > size.z ? 0 : size.y > size.z ? 1 : 2;
  for (size_t k = 0; k < s.i.size(); k += 3) order.push_back({s.v[s.i[k]].p[a] + s.v[s.i[k + 1]].p[a] + s.v[s.i[k + 2]].p[a], k});
  std::nth_element(order.begin(), order.begin() + order.size() / 2, order.end());
  Solid half[2];
  for (int h = 0; h < 2; h++) {
    vector<int> map(s.v.size(), -1);
    for (size_t k = h ? order.size() / 2 : 0; k < (h ? order.size() : order.size() / 2); k++)
      for (int c = 0; c < 3; c++) {
        unsigned from = s.i[order[k].second + c];
        if (map[from] < 0) {
          map[from] = half[h].v.size();
          half[h].v.push_back(s.v[from]);
        }
        half[h].i.push_back(map[from]);
      }
    split(half[h], out);
  }
}
struct Palette {
  vector<V> color;
  std::map<unsigned, int> at;
  int bits = 6;
  unsigned key(V c) const {
    unsigned r = 0;
    for (int k = 0; k < 3; k++) r = r << bits | unsigned(clamp(c[k], 0, 1) * ((1 << bits) - 1) + 0.5f);
    return r;
  }
  void build(const vector<Layer> &layers) {
    for (bits = 6; bits > 2; bits--) {
      std::map<unsigned, std::pair<V, int>> sum;
      for (const Layer &l : layers)
        for (const Dot &d : l.solid.v) {
          auto &q = sum[key(d.c)];
          q.first = q.first + d.c;
          q.second++;
        }
      if (sum.size() > 250) continue;
      for (auto &s : sum) {
        at[s.first] = color.size();
        color.push_back(s.second.first * (1.f / s.second.second));
      }
      return;
    }
  }
};
int main(int argc, char **argv) {
  if (argc < 3) return puts("scenery recipes.txt out-folder [cache-folder]"), 1;
  std::ifstream in(argv[1]);
  string out = argv[2], cache = argc > 3 ? argv[3] : "", row;
  vector<Look> looks;
  while (std::getline(in, row)) {
    std::istringstream s(row);
    char type;
    if (!(s >> type)) continue;
    if (type == 'M') {
      looks.emplace_back();
      s >> looks.back().key;
    } else if (type == 'P') {
      Part p;
      V z;
      s >> p.shape >> z.x >> z.y >> z.z >> p.t.x >> p.t.y >> p.t.z;
      for (float &r : p.r) s >> r;
      s >> p.rgb[0] >> p.rgb[1] >> p.rgb[2] >> p.material >> p.clear >> p.refl;
      for (string f; s >> f;) p.form.push_back(f);
      if (p.shape == 'S') {
        float d = min(z.x, min(z.y, z.z));
        z = V(d, d, d);
      }
      p.h = vmax(z * 0.5f, V(0.002f, 0.002f, 0.002f));
      p.color = V(srgb(p.rgb[0]), srgb(p.rgb[1]), srgb(p.rgb[2]));
      if (p.kind() == "cut" && p.form.size() > 2) p.outline = points(p.form[2]), p.along = 'z';
      if (p.kind() == "turn" && p.form.size() > 4) {
        p.outline = points(p.form[4]), p.along = p.shape == 'C' ? 'x' : 'y';
        V a = p.outline.front(), b = p.outline.back();
        if (std::fabs(a.x - b.x) > 0.02f || p.outline.size() < 3) p.outline.push_back(V(0, b.y, 0)), p.outline.push_back(V(0, a.y, 0));
      }
      p.bounds();
      looks.back().parts.push_back(p);
      looks.back().text += row + "\n";
    }
  }
  std::atomic<size_t> next(0), tris(0), fresh(0);
  std::mutex lock;
  std::map<uint64_t, string> blobs;
  vector<string> index(looks.size());
  vector<size_t> weight(looks.size());
  auto work = [&] {
    for (size_t k; (k = next++) < looks.size();) {
      Look &l = looks[k];
      char name[40];
      snprintf(name, sizeof name, "/%016llx", (unsigned long long)hash(l.text, hash("s6")));
      string file = cache.empty() ? "" : cache + name, saved;
      if (!file.empty()) {
        std::ifstream f(file, std::ios::binary);
        std::stringstream b;
        b << f.rdbuf();
        saved = b.str();
      }
      if (saved.empty()) {
        build(l);
        fresh++;
        Palette pal;
        pal.build(l.layers);
        saved = "K ";
        for (V c : pal.color) {
          char h[8];
          snprintf(h, sizeof h, "%02x%02x%02x", int(c.x * 255 + 0.5f), int(c.y * 255 + 0.5f), int(c.z * 255 + 0.5f));
          saved += h;
        }
        saved += "\n";
        for (Layer &y : l.layers) {
          if (y.solid.i.empty()) continue;
          vector<Solid> pieces;
          split(y.solid, pieces);
          for (Solid &s : pieces) {
            Group g;
            for (Dot &d : s.v) {
              Vert v;
              v.p = d.p;
              v.n = d.n;
              v.light = d.light;
              v.rim = pal.at[pal.key(d.c)] / 7.f;
              g.mesh.v.push_back(v);
            }
            g.mesh.i = s.i;
            pack(g);
            const string &b = g.blob;
            char buf[300];
            snprintf(buf, sizeof buf, "G %016llx %s %d %d %d %.2f %d %d %.4f %.4f %.4f %.4f %.4f %.4f %zu\n", (unsigned long long)hash(b), y.material.c_str(), int(y.color.x * 255 + 0.5f), int(y.color.y * 255 + 0.5f), int(y.color.z * 255 + 0.5f), y.clear, (unsigned char)b[0] | (unsigned char)b[1] << 8, (unsigned char)b[2] | (unsigned char)b[3] << 8, g.center.x, g.center.y, g.center.z, g.size.x, g.size.y, g.size.z, b.size());
            saved += buf + b;
          }
        }
        l.layers.clear();
        if (!file.empty()) std::ofstream(file, std::ios::binary) << saved;
      }
      string text = "M " + l.key + "\n";
      for (size_t at = 0; at < saved.size();) {
        size_t end = saved.find('\n', at);
        string one = saved.substr(at, end - at);
        text += one + "\n";
        at = end + 1;
        if (one[0] != 'G') continue;
        size_t size = strtoull(one.c_str() + one.rfind(' '), nullptr, 10);
        uint64_t id = strtoull(one.c_str() + 2, nullptr, 16);
        size_t t = (unsigned char)saved[at + 2] | (unsigned char)saved[at + 3] << 8;
        tris += t;
        weight[k] += t;
        std::lock_guard<std::mutex> hold(lock);
        blobs.emplace(id, saved.substr(at, size));
        at += size;
      }
      index[k] = text;
      l.parts.clear();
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
  printf("%zu looks (%zu new), %zu triangles, %.2f MB\n", looks.size(), fresh.load(), tris.load(), at / 1e6);
}
