// Every icon of the interface as a small toy, modelled here and photographed by stage.html.
// Coordinates: +x right, +y up, +z towards the viewer. Sizes don't matter, each icon is fitted to its picture.
import * as T from 'three';
import { RoundedBoxGeometry } from 'three/examples/jsm/geometries/RoundedBoxGeometry.js';
import { mergeVertices } from 'three/examples/jsm/utils/BufferGeometryUtils.js';

const PI = Math.PI;
export function kit(group) {
	const k = { group };
	const SKIN = {
		toy: { roughness: 0.36, clearcoat: 0.9, clearcoatRoughness: 0.22, metalness: 0 },
		soft: { roughness: 0.75, clearcoat: 0.15, clearcoatRoughness: 0.5 },
		metal: { roughness: 0.3, metalness: 0.5, clearcoat: 1, clearcoatRoughness: 0.12, shine: 0.22 },
		gem: { roughness: 0.12, metalness: 0.25, clearcoat: 1, clearcoatRoughness: 0.05, flatShading: true, shine: 0.12 },
		glass: { roughness: 0.06, metalness: 0, clearcoat: 1, clearcoatRoughness: 0.04, transparent: true, opacity: 0.2, depthWrite: false },
		glow: { roughness: 0.5, glow: 0.6 },
		juice: { roughness: 0.3, clearcoat: 1, clearcoatRoughness: 0.1, shine: 0.3 },
	};
	const cache = {};
	k.mat = (color, skin = 'toy') => {
		const key = color + skin;
		if (!cache[key]) {
			const { glow, shine, ...o } = SKIN[skin];
			const m = new T.MeshPhysicalMaterial({ color, ...o });
			if (glow) { m.emissive = new T.Color(color); m.emissiveIntensity = glow; }
			if (shine) { m.emissive = new T.Color(color); m.emissiveIntensity = shine; }
			cache[key] = m;
		}
		return cache[key];
	};
	const put = (geo, color, o = {}) => {
		const m = new T.Mesh(geo, k.mat(color, o.skin));
		m.position.set(o.x || 0, o.y || 0, o.z || 0);
		m.rotation.set(o.rx || 0, o.ry || 0, o.rz || 0, 'ZYX');
		if (o.sx || o.sy || o.sz) m.scale.set(o.sx || 1, o.sy || 1, o.sz || 1);
		m.castShadow = o.skin !== 'glass' && o.skin !== 'glow';
		m.receiveShadow = o.skin !== 'glass' && !o.noshade;
		if (o.order) m.renderOrder = o.order;
		k.group.add(m);
		return m;
	};
	k.put = put;
	k.ball = (x, y, z, r, color, o = {}) => {
		const s = Array.isArray(r) ? r : [r, r, r];
		return put(new T.SphereGeometry(1, 48, 32), color, { x, y, z, sx: s[0], sy: s[1], sz: s[2], ...o });
	};
	k.box = (x, y, z, w, h, d, r, color, o = {}) => put(new RoundedBoxGeometry(w, h, d, 6, Math.min(r, w / 2.01, h / 2.01, d / 2.01)), color, { x, y, z, ...o });
	// a turned shape; the profile is a list of [radius, height], corners are rounded by r
	k.turned = (profile, color, o = {}) => {
		const pts = [];
		if (profile[0][1] > profile[profile.length - 1][1]) profile = [...profile].reverse();
		const r = o.r ?? 0.06;
		profile.forEach((p, i) => {
			const a = profile[i - 1], b = profile[i + 1];
			if (!a || !b || p[2] === 0) return pts.push(new T.Vector2(p[0], p[1]));
			const v = new T.Vector2(p[0], p[1]);
			const da = new T.Vector2(a[0], a[1]).sub(v), db = new T.Vector2(b[0], b[1]).sub(v);
			const q = Math.min(p[2] ?? r, da.length() * 0.49, db.length() * 0.49);
			const s = v.clone().add(da.setLength(q)), e = v.clone().add(db.setLength(q));
			for (let t = 0; t <= 6; t++) {
				const u = t / 6;
				pts.push(new T.Vector2((1 - u) ** 2 * s.x + 2 * u * (1 - u) * v.x + u * u * e.x, (1 - u) ** 2 * s.y + 2 * u * (1 - u) * v.y + u * u * e.y));
			}
		});
		return put(new T.LatheGeometry(pts, o.seg || 72), color, o);
	};
	k.cyl = (x, y, z, r, h, color, o = {}) => k.turned([[0, -h / 2, 0], [o.r1 ?? r, -h / 2], [r, h / 2], [0, h / 2, 0]], color, { x, y, z, ...o });
	// coin-like disc facing the viewer
	k.disc = (x, y, z, r, d, color, o = {}) => k.cyl(x, y, z, r, d, color, { rx: PI / 2, ...o });
	k.ring = (x, y, z, r, t, color, o = {}) => put(new T.TorusGeometry(r, t, 24, 72, o.arc || PI * 2), color, { x, y, z, ...o });
	k.tube = (points, r, color, o = {}) => {
		const curve = new T.CatmullRomCurve3(points.map((p) => new T.Vector3(p[0], p[1], p[2] || 0)), o.closed || false, 'centripetal');
		const mesh = put(new T.TubeGeometry(curve, 80, r, 20, o.closed || false), color, o);
		if (!o.closed) for (const p of [points[0], points[points.length - 1]]) put(new T.SphereGeometry(r, 20, 14), color, { ...o, x: p[0], y: p[1], z: p[2] || 0 });
		return mesh;
	};
	// a flat outline pressed out of the page and puffed up: points or a T.Shape
	k.slab = (shape, depth, puff, color, o = {}) => {
		if (Array.isArray(shape)) shape = k.poly(shape, o.round ?? 0);
		let g = new T.ExtrudeGeometry(shape, { depth: Math.max(0.001, depth), bevelEnabled: puff > 0, bevelThickness: o.lift ?? puff, bevelSize: puff, bevelOffset: -puff, bevelSegments: 10, curveSegments: 28 });
		g.translate(0, 0, -depth / 2);
		g.deleteAttribute('uv');
		if (o.smooth !== false) {
			g.deleteAttribute('normal');
			g = mergeVertices(g, 1e-4);
			g.computeVertexNormals();
			// keep the flat front flat
			g = crease(g, o.crease ?? 0.9);
		}
		return put(g, color, o);
	};
	// like slab, but swollen by the distance to its edge: clean even at sharp tips
	k.puffy = (shape, depth, puff, color, o = {}) => {
		if (Array.isArray(shape)) shape = k.poly(shape, o.round ?? 0);
		const line = shape.getPoints(24), n = line.length, N = 120;
		const lo = [Infinity, Infinity], hi = [-Infinity, -Infinity];
		for (const p of line) { lo[0] = Math.min(lo[0], p.x); lo[1] = Math.min(lo[1], p.y); hi[0] = Math.max(hi[0], p.x); hi[1] = Math.max(hi[1], p.y); }
		const step = Math.max(hi[0] - lo[0], hi[1] - lo[1]) / (N - 4), W = Math.ceil((hi[0] - lo[0]) / step) + 4, H = Math.ceil((hi[1] - lo[1]) / step) + 4;
		const X = (i) => lo[0] + (i - 1.5) * step, Y = (j) => lo[1] + (j - 1.5) * step;
		const far = (x, y) => { let d = Infinity, inside = false; for (let i = 0, j = n - 1; i < n; j = i++) { const a = line[j], b = line[i]; const ex = b.x - a.x, ey = b.y - a.y, wx = x - a.x, wy = y - a.y; const t = Math.max(0, Math.min(1, (wx * ex + wy * ey) / (ex * ex + ey * ey || 1))); d = Math.min(d, (wx - ex * t) ** 2 + (wy - ey * t) ** 2); if (a.y > y !== b.y > y && x < ex * (y - a.y) / ey + a.x) inside = !inside; } return (inside ? 1 : -1) * Math.sqrt(d); };
		const D = new Float32Array(W * H); for (let i = 0; i < W; i++) for (let j = 0; j < H; j++) D[i * H + j] = far(X(i), Y(j));
		const rise = (d) => depth / 2 + (o.lift ?? puff) * Math.sqrt(1 - (1 - Math.min(1, Math.max(0, d) / puff)) ** 2);
		const P = [];
		const at = (c, s) => P.push(c[0], c[1], s * rise(c[2]));
		for (let i = 0; i < W - 1; i++) for (let j = 0; j < H - 1; j++) {
			const c = [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]].map(([a, b]) => [X(a), Y(b), D[a * H + b]]);
			const out = []; let edge = [];
			for (let q = 0; q < 4; q++) { const a = c[q], b = c[(q + 1) % 4]; if (a[2] > 0) out.push(a); if (a[2] > 0 !== b[2] > 0) { const t = a[2] / (a[2] - b[2]); const e = [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, 0]; out.push(e); edge.push(e); } }
			for (let q = 1; q + 1 < out.length; q++) { at(out[0], 1); at(out[q], 1); at(out[q + 1], 1); at(out[0], -1); at(out[q + 1], -1); at(out[q], -1); }
			if (edge.length === 2) { const [a, b] = edge; const m = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]; const inx = c.reduce((s, v) => s + (v[2] > 0 ? v[0] - m[0] : m[0] - v[0]), 0), iny = c.reduce((s, v) => s + (v[2] > 0 ? v[1] - m[1] : m[1] - v[1]), 0); const flip = (b[0] - a[0]) * iny - (b[1] - a[1]) * inx < 0; const [u, v] = flip ? [b, a] : [a, b]; at(u, -1); at(v, -1); at(v, 1); at(u, -1); at(v, 1); at(u, 1); }
		}
		let g = new T.BufferGeometry(); g.setAttribute('position', new T.Float32BufferAttribute(P, 3)); g = mergeVertices(g, step * 0.02); g.computeVertexNormals();
		return put(g, color, o);
	};
	// polygon with rounded corners
	k.poly = (pts, r = 0) => {
		const s = new T.Shape();
		const n = pts.length;
		pts.forEach((p, i) => {
			const v = new T.Vector2(p[0], p[1]);
			const a = new T.Vector2(...pts[(i + n - 1) % n]).sub(v), b = new T.Vector2(...pts[(i + 1) % n]).sub(v);
			const q = Math.min(p[2] ?? r, a.length() * 0.49, b.length() * 0.49);
			if (q <= 0.0001) { i ? s.lineTo(v.x, v.y) : s.moveTo(v.x, v.y); return; }
			const f = v.clone().add(a.setLength(q)), t = v.clone().add(b.setLength(q));
			i ? s.lineTo(f.x, f.y) : s.moveTo(f.x, f.y);
			s.quadraticCurveTo(v.x, v.y, t.x, t.y);
		});
		s.closePath();
		return s;
	};
	k.star = (n, R, r, turn = 0) => Array.from({ length: n * 2 }, (_, i) => { const a = turn + PI / 2 + i * PI / n, q = i % 2 ? r : R; return [Math.cos(a) * q, Math.sin(a) * q]; });
	k.in = (o, fn) => {
		const g = new T.Group();
		g.position.set(o.x || 0, o.y || 0, o.z || 0);
		g.rotation.set(o.rx || 0, o.ry || 0, o.rz || 0, 'ZYX');
		if (o.s) g.scale.setScalar(o.s);
		const old = k.group;
		old.add(g);
		k.group = g;
		fn();
		k.group = old;
		return g;
	};
	return k;
}
// splits smooth normals where neighbouring faces meet at a sharp angle
function crease(geo, angle) {
	const g = geo.toNonIndexed(), p = g.attributes.position, n = p.count, N = new Float32Array(n * 3), faces = [];
	const a = new T.Vector3(), b = new T.Vector3(), c = new T.Vector3(), key = {};
	for (let i = 0; i < n; i += 3) {
		a.fromBufferAttribute(p, i); b.fromBufferAttribute(p, i + 1); c.fromBufferAttribute(p, i + 2);
		const f = b.clone().sub(a).cross(c.clone().sub(a)); // area-weighted
		faces.push(f, f.clone().normalize());
		for (let j = 0; j < 3; j++) { const h = [p.getX(i + j), p.getY(i + j), p.getZ(i + j)].map((v) => Math.round(v * 5000)).join(); (key[h] = key[h] || []).push(i / 3); }
	}
	const cos = Math.cos(angle), sum = new T.Vector3();
	for (let i = 0; i < n; i++) {
		const me = faces[((i / 3) | 0) * 2 + 1];
		const h = [p.getX(i), p.getY(i), p.getZ(i)].map((v) => Math.round(v * 5000)).join();
		sum.set(0, 0, 0);
		for (const f of key[h]) if (faces[f * 2 + 1].dot(me) > cos) sum.add(faces[f * 2]);
		sum.normalize();
		N.set([sum.x, sum.y, sum.z], i * 3);
	}
	g.setAttribute('normal', new T.BufferAttribute(N, 3));
	return g;
}

const GOLD = '#ffb400', GOLD2 = '#ffd53e', AMBER = '#f08a00', WOOD = '#a8622f', WOOD2 = '#7c4320', SILVER = '#c9d4ee', STEEL = '#8d9ac4', INK = '#2b2350', WHITE = '#ffffff', CREAM = '#fff4dc';
const heart = (s = 1) => { const h = new T.Shape(); h.moveTo(0, -1.05 * s); h.bezierCurveTo(-0.35 * s, -0.72 * s, -1.2 * s, -0.2 * s, -1.2 * s, 0.42 * s); h.bezierCurveTo(-1.2 * s, 1.12 * s, -0.3 * s, 1.22 * s, 0, 0.62 * s); h.bezierCurveTo(0.3 * s, 1.22 * s, 1.2 * s, 1.12 * s, 1.2 * s, 0.42 * s); h.bezierCurveTo(1.2 * s, -0.2 * s, 0.35 * s, -0.72 * s, 0, -1.05 * s); return h; };
const drop = (s = 1) => { const h = new T.Shape(); h.moveTo(0, 1.3 * s); h.bezierCurveTo(0.2 * s, 0.75 * s, 0.95 * s, 0.25 * s, 0.95 * s, -0.4 * s); h.bezierCurveTo(0.95 * s, -1 * s, 0.5 * s, -1.3 * s, 0, -1.3 * s); h.bezierCurveTo(-0.5 * s, -1.3 * s, -0.95 * s, -1 * s, -0.95 * s, -0.4 * s); h.bezierCurveTo(-0.95 * s, 0.25 * s, -0.2 * s, 0.75 * s, 0, 1.3 * s); return h; };
const flame = (s = 1) => { const h = new T.Shape(); h.moveTo(0.1 * s, 1.5 * s); h.bezierCurveTo(0.15 * s, 0.9 * s, 1 * s, 0.5 * s, 1 * s, -0.45 * s); h.bezierCurveTo(1 * s, -1.1 * s, 0.5 * s, -1.4 * s, 0, -1.4 * s); h.bezierCurveTo(-0.5 * s, -1.4 * s, -1 * s, -1.05 * s, -1 * s, -0.4 * s); h.bezierCurveTo(-1 * s, 0.05 * s, -0.75 * s, 0.35 * s, -0.6 * s, 0.6 * s); h.bezierCurveTo(-0.5 * s, 0.3 * s, -0.35 * s, 0.2 * s, -0.25 * s, 0.2 * s); h.bezierCurveTo(-0.3 * s, 0.7 * s, -0.2 * s, 1.2 * s, 0.1 * s, 1.5 * s); return h; };
// a plump star: a disc whose rim follows a star, swollen in the middle
const star5 = (k, R, color, o = {}) => {
	const n = 160, m = 26, P = [], I = [];
	const rim = (a) => { const s = Math.abs(((a - PI / 2) / (PI * 2 / 5) % 1 + 1) % 1 - 0.5) * 2; const u = s ** 1.25; return R * (0.6 + 0.4 * (0.9 * u + 0.1 * u * u)); };
	for (const side of [1, -1]) {
		const base = P.length / 3;
		for (let i = 0; i <= m; i++) for (let j = 0; j < n; j++) {
			const a = j / n * PI * 2, t = Math.sin(i / m * PI / 2), q = rim(a), ridge = q / R;
			P.push(Math.cos(a) * q * t, Math.sin(a) * q * t, side * (R * 0.4 * Math.sqrt(Math.max(0, 1 - t ** 2.4)) * (0.55 + 0.45 * ridge) + 0.0));
		}
		for (let i = 0; i < m; i++) for (let j = 0; j < n; j++) { const a = base + i * n + j, b = base + i * n + (j + 1) % n, c = a + n, d = b + n; side > 0 ? I.push(a, c, b, b, c, d) : I.push(a, b, c, b, d, c); }
	}
	const g = new T.BufferGeometry(); g.setAttribute('position', new T.Float32BufferAttribute(P, 3)); g.setIndex(I); const w = mergeVertices(g, 1e-4); w.computeVertexNormals();
	return k.put(w, color, o);
};
const bolt = (k, s, color, o = {}) => k.puffy(k.poly([[0.32, 1.35], [-0.85, -0.18], [-0.12, -0.18], [-0.42, -1.35], [0.85, 0.3], [0.08, 0.3]].map((p) => [p[0] * s, p[1] * s]), 0.1 * s), 0.2 * s, 0.24 * s, color, o);
const arrowUp = (k, color, o = {}) => k.puffy(k.poly([[0, 1.3], [1.15, 0.12], [0.52, 0.12], [0.52, -1.25], [-0.52, -1.25], [-0.52, 0.12], [-1.15, 0.12]], 0.2), 0.3, 0.3, color, o);
const cutGem = (k, color, light, o = {}) => k.in(o, () => { // a brilliant, seen a little from above
	const w = 1.25, h1 = 0.42, h2 = -1.15, n = 8, P = [], push = (...v) => v.forEach((q) => P.push(...q));
	const ringA = [], ringB = [];
	for (let i = 0; i < n; i++) { const a = (i + 0.5) / n * PI * 2, b = i / n * PI * 2; ringA.push([Math.cos(a) * 0.72, h1 + 0.36, Math.sin(a) * 0.72]); ringB.push([Math.cos(b) * w, h1 - 0.12, Math.sin(b) * w]); }
	for (let i = 0; i < n; i++) {
		const j = (i + 1) % n;
		push([0, h1 + 0.36, 0], ringA[j], ringA[i]);
		push(ringA[i], ringB[j], ringB[i]);
		push(ringA[i], ringA[j], ringB[j]);
		push(ringB[i], ringB[j], [0, h2, 0]);
	}
	const g = new T.BufferGeometry(); g.setAttribute('position', new T.Float32BufferAttribute(P, 3)); g.computeVertexNormals();
	k.put(g, color, { skin: 'gem' });
});
const flask = (color, light, extra) => (k) => {
	k.turned([[0, -1.28, 0], [0.62, -1.28, 0.3], [1.16, -0.75, 0.5], [1.0, 0.05, 0.5], [0.42, 0.42, 0.2], [0.42, 0.9, 0.04], [0.56, 0.92, 0.05], [0.56, 1.1, 0.05], [0, 1.1, 0]], '#e8f6ff', { skin: 'glass', order: 5 });
	k.turned([[0, -1.18, 0], [0.56, -1.18, 0.3], [1.04, -0.72, 0.45], [0.94, -0.12, 0.1], [0, -0.12, 0]], color, { skin: 'juice' });
	k.cyl(0, -0.12, 0, 0.93, 0.06, light, { skin: 'glow' });
	k.cyl(0, 1.25, 0, 0.4, 0.46, WOOD, { r1: 0.34, skin: 'soft' });
	k.ring(0, 0.98, 0, 0.5, 0.09, '#d5ecff', { rx: PI / 2 });
	for (const [x, y, r] of [[-0.35, -0.55, 0.13], [0.3, -0.85, 0.1], [0.42, -0.4, 0.08], [-0.05, -0.9, 0.07]]) k.ball(x, y, 0.95, r, light, { skin: 'glow' });
	k.tube([[-0.82, -0.95, 0.55], [-0.98, -0.6, 0.5], [-0.86, -0.18, 0.5]], 0.06, WHITE, { skin: 'glow', order: 6 });
	extra?.(k);
};
const medal = (color, dark, light) => (k) => {
	for (const s of [-1, 1]) k.slab([[s * 0.15, 1.35], [s * 1.0, 1.35], [s * 0.45, -0.2], [s * -0.3, -0.2]], 0.1, 0.05, s > 0 ? '#ff4d6d' : '#3f7bff', { z: s * 0.08 - 0.15, round: 0.04 });
	k.disc(0, -0.45, 0, 1.0, 0.34, color, { skin: 'metal', r: 0.1 });
	k.ring(0, -0.45, 0.17, 0.8, 0.07, light, { skin: 'metal' });
	star5(k, 0.62, light, { y: -0.45, z: 0.16, skin: 'metal' });
};
const jewel = (ring, light, fn) => (k) => { // a charm: a motif in a round locket
	k.ring(0, 1.42, 0, 0.24, 0.09, ring, { skin: 'metal' });
	k.disc(0, 0, -0.12, 1.12, 0.3, '#3b2a66', { r: 0.05 });
	k.ring(0, 0, 0.02, 1.14, 0.17, ring, { skin: 'metal' });
	for (let i = 0; i < 8; i++) { const a = (i + 0.5) / 8 * PI * 2; k.ball(Math.cos(a) * 1.14, Math.sin(a) * 1.14, 0.17, 0.085, light, { skin: 'metal' }); }
	k.in({ z: 0.2 }, () => fn(k));
};
const clover = (k, s, o = {}) => k.in(o, () => {
	k.tube([[0, 0, -0.05], [0.12 * s, -0.7 * s, -0.05], [0.5 * s, -1.35 * s, -0.05]], 0.1 * s, '#2f9e44');
	for (let i = 0; i < 4; i++) k.in({ rz: i * PI / 2 + PI / 4 }, () => {
		k.puffy(heart(0.56 * s), 0.12 * s, 0.17 * s, i % 2 ? '#3ed45c' : '#2fc24e', { y: 0.62 * s, crease: 2 });
		k.tube([[0, 0.18 * s, 0.24 * s], [0, 0.72 * s, 0.25 * s]], 0.035 * s, '#8df58f');
	});
	k.ball(0, 0, 0.12 * s, 0.17 * s, '#8df58f');
});
const crown = (k, o = {}) => k.in(o, () => {
	const n = 5, R = 1.12;
	const shape = [];
	k.turned([[0.96, -0.95], [1.12, -0.95], [1.16, -0.5], [1.0, -0.5]], GOLD, { skin: 'metal', r: 0.05 });
	for (let i = 0; i < n; i++) {
		const a = PI / 2 + i / n * PI * 2;
		k.in({ ry: -a + PI / 2 }, () => {
			k.slab([[-0.74, -0.75], [0.74, -0.75], [0.62, -0.1], [0, 0.98], [-0.62, -0.1]], 0.02, 0.06, i % 2 ? GOLD : GOLD2, { z: 0.98, rx: 0.08, round: 0.06, skin: 'metal' });
			k.ball(0, 1.02, 1.1, 0.19, i % 2 ? '#3fa9ff' : '#ff3f74');
		});
	}
	k.turned([[0, -0.6, 0], [0.92, -0.6], [0.86, 0.1, 0.3], [0, 0.32, 0]], '#d63b5e', { skin: 'soft' });
	for (let i = 0; i < 8; i++) { const a = i / 8 * PI * 2; k.ball(Math.sin(a) * 1.13, -0.72, Math.cos(a) * 1.13, 0.12, i % 2 ? '#ff4d7e' : '#56c8ff'); }
});
const dieFace = { 1: [[0, 0]], 2: [[-1, 1], [1, -1]], 3: [[-1, 1], [0, 0], [1, -1]], 4: [[-1, 1], [1, 1], [-1, -1], [1, -1]], 5: [[-1, 1], [1, 1], [-1, -1], [1, -1], [0, 0]], 6: [[-1, 1], [1, 1], [-1, 0], [1, 0], [-1, -1], [1, -1]] };
const die = (k, s, body, pip, o = {}, faces = [5, 3, 1]) => k.in(o, () => {
	k.box(0, 0, 0, 2 * s, 2 * s, 2 * s, 0.34 * s, body);
	const put = (n, place) => dieFace[n].forEach(([u, v]) => { const r = n === 1 ? 0.36 * s : 0.225 * s; const m = place(u * 0.52 * s, v * 0.52 * s); k.ball(m[0], m[1], m[2], m[3].map((q) => (q ? 0.05 * s : r)), n === 1 ? '#ff3b62' : pip, { skin: 'soft' }); });
	put(faces[0], (u, v) => [u, v, 0.985 * s, [0, 0, 1]]);
	put(faces[1], (u, v) => [0.985 * s, u, v, [1, 0, 0]]);
	put(faces[2], (u, v) => [u, 0.985 * s, v, [0, 1, 0]]);
});
const DICE = { rx: 0.5, ry: -0.62, rz: 0 };

export const ICONS = {
	coin: (k) => { k.in({ ry: -0.35, rx: 0.08 }, () => {
		k.disc(0, 0, 0, 1.3, 0.36, GOLD, { skin: 'metal', r: 0.1 });
		k.ring(0, 0, 0.17, 1.12, 0.11, GOLD2, { skin: 'metal' });
		star5(k, 0.78, '#ffe27a', { z: 0.16, skin: 'metal' });
	}); },
	gem: (k) => { cutGem(k, '#25a5ff', '#bfeaff', { rx: 0.42, ry: 0.2 }); k.slab(k.star(4, 0.34, 0.09), 0.02, 0.02, WHITE, { x: 0.86, y: 0.98, z: 0.9, skin: 'glow' }); },
	sword: (k) => { k.in({ rz: -PI / 4 }, () => {
		k.slab([[0, 2.35], [0.36, 1.85], [0.3, -0.2], [-0.3, -0.2], [-0.36, 1.85]], 0.05, 0.12, '#dfe9ff', { skin: 'metal', round: 0.03, lift: 0.14, crease: 0.4 });
		k.slab([[0, 1.95], [0.07, 1.7], [0.06, -0.1], [-0.06, -0.1], [-0.07, 1.7]], 0.3, 0.03, '#8fb4ff', { round: 0.02 });
		k.tube([[-0.95, -0.12, 0], [-0.5, -0.32, 0], [0, -0.3, 0], [0.5, -0.32, 0], [0.95, -0.12, 0]], 0.17, GOLD, { skin: 'metal' });
		k.cyl(0, -0.85, 0, 0.17, 0.95, '#a33a4a', { skin: 'soft' });
		for (let i = 0; i < 3; i++) k.ring(0, -0.6 - i * 0.24, 0, 0.18, 0.04, '#d8606c', { rx: PI / 2 });
		k.ball(0, -1.42, 0, 0.27, GOLD, { skin: 'metal' });
		k.ball(0, -0.3, 0.17, 0.15, '#ff3f74');
	}); },
	paw: (k) => {
		const c = '#ff9ec4', d = '#ffd3e4';
		const pad = new T.Shape(); pad.moveTo(0, 0.15); pad.bezierCurveTo(0.5, 0.15, 1.05, -0.45, 1.05, -0.95); pad.bezierCurveTo(1.05, -1.45, 0.45, -1.42, 0, -1.25); pad.bezierCurveTo(-0.45, -1.42, -1.05, -1.45, -1.05, -0.95); pad.bezierCurveTo(-1.05, -0.45, -0.5, 0.15, 0, 0.15);
		k.slab(pad, 0.16, 0.34, c, { crease: 2 });
		for (const [x, y, r, s] of [[-1.12, 0.12, 0.34, 0.92], [-0.42, 0.78, 0.38, 1], [0.42, 0.78, 0.38, 1], [1.12, 0.12, 0.34, 0.92]]) k.ball(x, y, 0, [r, r * 1.34, 0.34], c, { rz: -x * 0.32 });
		k.ball(-0.35, -0.45, 0.4, [0.28, 0.13, 0.05], d, { rz: 0.6, skin: 'glow' });
	},
	island: (k) => {
		k.turned([[0, -1.25, 0], [0.55, -1.15, 0.2], [1.3, -0.55, 0.2], [1.2, -0.4, 0.1], [0, -0.4, 0]], '#c98a4c', { skin: 'soft' });
		k.turned([[0, -0.62, 0], [1.42, -0.62, 0.16], [1.38, -0.36, 0.2], [0.7, -0.18, 0.4], [0, -0.12, 0]], '#5fd44f', { skin: 'soft' });
		k.tube([[0.05, -0.25, 0], [0.12, 0.35, 0], [-0.1, 0.95, 0]], 0.12, WOOD, { skin: 'soft' });
		for (let i = 0; i < 6; i++) k.in({ x: -0.1, y: 0.98, ry: i / 6 * PI * 2 + 0.35 }, () => k.slab([[0, 0.12], [0.55, 0.34], [1.15, 0.02], [1.32, -0.42], [0.85, -0.12], [0.4, -0.02], [0, -0.12]], 0.1, 0.07, i % 2 ? '#2fbf56' : '#3fdc68', { round: 0.14 }));
		for (const [x, z] of [[0.08, 0.16], [-0.22, 0.1]]) k.ball(x, 0.82, z, 0.15, '#8a4b25');
		k.ball(-0.85, -0.12, 0.6, [0.3, 0.24, 0.26], '#aab0d0', { skin: 'soft' });
		k.ball(0.85, -0.14, 0.5, 0.18, '#ff6f9f', { skin: 'soft' });
	},
	// for the skill tree
	magnet: (k) => { k.in({ rz: -0.6, ry: -0.3, y: 0.1 }, () => {
		k.tube([[-0.82, 0.75, 0], [-0.82, 0.1, 0], [-0.62, -0.62, 0], [0, -0.95, 0], [0.62, -0.62, 0], [0.82, 0.1, 0], [0.82, 0.75, 0]], 0.42, '#ff3d55');
		for (const s of [-1, 1]) k.cyl(s * 0.82, 0.98, 0, 0.45, 0.62, '#e8efff', { skin: 'metal' });
	}); for (const [x, y, s, r] of [[0.35, 1.25, 0.3, 0.4], [1.28, 0.55, 0.24, -0.5], [1.12, 1.3, 0.17, 0.2]]) k.in({ x, y, z: 0.5, s, rz: r }, () => k.disc(0, 0, 0, 1, 0.4, GOLD, { skin: 'metal' })); },
	boot: (k) => { k.in({ ry: -0.35, rz: 0.06 }, () => {
		k.slab([[-0.85, 1.25, 0.2], [0.12, 1.25, 0.2], [0.18, 0.2, 0.3], [0.75, -0.12, 0.4], [1.35, -0.35, 0.3], [1.38, -0.85, 0.2], [-0.95, -0.85, 0.2], [-0.8, 0.1, 0.4]], 0.5, 0.26, '#22c3f2', { crease: 2 });
		k.box(0.2, -1.02, 0, 2.6, 0.34, 1.12, 0.16, WHITE);
		k.box(-0.36, 1.18, 0, 1.24, 0.34, 1.06, 0.16, '#ffd23c');
		for (let i = 0; i < 3; i++) k.box(0.2 + i * 0.2, 0.42 - i * 0.24, 0, 0.42, 0.12, 1.1, 0.06, WHITE, { rz: -0.5 });
	}); k.in({ x: -1.05, y: 0.42, z: 0.35, rz: 0.35 }, () => { for (let i = 0; i < 3; i++) k.slab([[0, 0.05], [-0.4, 0.42 - i * 0.02, 0.1], [-1.0 + i * 0.18, 0.4 - i * 0.05, 0.1], [-0.55, 0.02], [0, -0.14]], 0.05, 0.08, i % 2 ? '#e4f1ff' : WHITE, { y: -i * 0.3, round: 0.08 }); }); },
	fist: (k) => { k.in({ rz: -0.35, ry: -0.35 }, () => {
		k.ball(0.05, 0.38, 0, [0.98, 0.95, 0.72], '#ff3b4e');
		k.ball(-0.72, 0.02, 0.32, [0.42, 0.62, 0.42], '#ff5a68', { rz: 0.35 });
		k.cyl(0.05, -0.78, 0, 0.66, 0.72, '#ff3b4e');
		k.cyl(0.05, -1.12, 0, 0.74, 0.42, WHITE);
		k.cyl(0.05, -0.62, 0, 0.7, 0.14, '#ffd23c');
		k.ball(0.32, 0.85, 0.5, [0.3, 0.15, 0.06], '#ffc3c8', { rz: -0.4, skin: 'glow' });
	}); },
	polish: (k) => { k.puffy(k.star(4, 1.45, 0.5), 0.16, 0.42, '#ff74cf', { x: -0.22, y: -0.12, rz: 0.12, ry: -0.2, round: 0.12 }); k.puffy(k.star(4, 0.72, 0.24), 0.12, 0.22, '#ffd23c', { x: 0.95, y: 0.95, z: 0.4, rz: -0.1 }); k.puffy(k.star(4, 0.52, 0.18), 0.1, 0.17, '#6fdcff', { x: 1.0, y: -0.98, z: 0.4 }); },
	hand: (k) => { k.in({ rz: 0.22, ry: 0.3 }, () => { // a glove that points down
		k.ball(0.06, 0.2, 0, [0.7, 0.66, 0.46], WHITE);
		k.ball(-0.32, -0.72, 0.06, [0.25, 0.82, 0.27], WHITE);
		k.ball(0.1, -0.34, 0.24, [0.24, 0.36, 0.28], WHITE); k.ball(0.42, -0.26, 0.22, [0.23, 0.34, 0.27], WHITE); k.ball(0.7, -0.08, 0.16, [0.2, 0.3, 0.24], WHITE);
		k.ball(-0.74, 0.12, 0.2, [0.22, 0.46, 0.24], WHITE, { rz: 0.75 });
		k.cyl(0.08, 0.92, 0, 0.62, 0.42, '#ff4fa6'); k.cyl(0.08, 1.12, 0, 0.68, 0.14, '#ffd23c');
	}); },
	compass: (k) => { k.in({ rx: 0.1, ry: -0.35 }, () => {
		k.disc(0, -0.1, 0, 1.22, 0.42, GOLD, { skin: 'metal', r: 0.12 }); k.disc(0, -0.1, 0.2, 0.96, 0.08, '#f7fbff'); k.ring(0, 1.28, 0, 0.26, 0.1, GOLD2, { skin: 'metal' });
		k.in({ y: -0.1, z: 0.32, rz: -0.65 }, () => { k.slab([[0, 0.8], [0.24, 0], [-0.24, 0]], 0.05, 0.07, '#ff3b55'); k.slab([[0, -0.8], [0.24, 0], [-0.24, 0]], 0.05, 0.07, '#2f9bff'); k.ball(0, 0, 0.1, 0.14, GOLD, { skin: 'metal' }); });
	}); },
	arrow: (k) => { arrowUp(k, '#4be065', { ry: -0.35, rx: 0.12 }); },
	star: (k) => { star5(k, 1.35, '#ffc21f', { ry: -0.12 }); k.ball(-0.42, 0.42, 0.42, [0.24, 0.11, 0.05], '#fff6c8', { rz: 0.7, skin: 'glow' }); },
	tree: (k) => {
		const p = [[0, -1.15], [-1.0, 0.05], [1.0, 0.05], [0, 1.15]];
		for (const [a, b] of [[0, 1], [0, 2], [1, 3], [2, 3]]) k.tube([[...p[a], -0.1], [...p[b], -0.1]], 0.12, '#f2ecff');
		const c = ['#ffc21f', '#ff4d6d', '#2fa8ff', '#a85bff'];
		p.forEach((q, i) => { k.ball(q[0], q[1], 0, 0.47, c[i]); k.ball(q[0] - 0.15, q[1] + 0.18, 0.4, [0.13, 0.08, 0.04], WHITE, { rz: 0.6, skin: 'glow' }); });
	},
	factory: (k) => { k.in({ ry: -0.45, rx: 0.16 }, () => {
		k.box(0, -0.75, 0, 2.7, 1.15, 1.5, 0.1, '#f2683c');
		k.box(0, -1.28, 0, 2.86, 0.26, 1.66, 0.08, '#8a5a78');
		for (let i = 0; i < 3; i++) k.slab([[-0.45, 0], [0.45, 0], [-0.45, 0.72]], 1.3, 0.06, '#ff8a52', { x: -0.86 + i * 0.86, y: -0.22, round: 0.05 });
		for (let i = 0; i < 3; i++) { k.box(-0.86 + i * 0.86, -0.72, 0.76, 0.56, 0.5, 0.1, 0.06, '#8a3a2c'); k.box(-0.86 + i * 0.86, -0.72, 0.79, 0.42, 0.36, 0.1, 0.05, '#ffe27a', { skin: 'glow' }); }
		k.cyl(0.95, 0.62, -0.3, 0.24, 1.6, '#7a6fa6', { r1: 0.3 });
		k.cyl(0.95, 1.4, -0.3, 0.32, 0.22, '#ff5c74');
		for (const [x, y, r] of [[0.85, 1.85, 0.3], [0.5, 2.1, 0.36], [0.05, 2.2, 0.28]]) k.ball(x, y, -0.3, r, '#f4f1ff', { skin: 'soft' });
	}); },
	gift: (k) => { k.in({ ry: -0.5, rx: 0.28 }, () => {
		k.box(0, -0.45, 0, 2, 1.5, 2, 0.12, '#ff3f62');
		k.box(0, 0.46, 0, 2.24, 0.5, 2.24, 0.12, '#ff6a84');
		k.box(0, -0.45, 0, 0.44, 1.52, 2.06, 0.05, GOLD2); k.box(0, -0.45, 0, 2.06, 1.52, 0.44, 0.05, GOLD2);
		k.box(0, 0.46, 0, 0.46, 0.54, 2.3, 0.08, GOLD2); k.box(0, 0.46, 0, 2.3, 0.54, 0.46, 0.08, GOLD2);
		for (const s of [-1, 1]) { k.ring(s * 0.46, 1.0, 0, 0.32, 0.15, GOLD, { ry: 0.5, sy: 0.8, rz: s * 0.4 }); k.slab([[0, 0], [s * 0.75, -0.18], [s * 0.6, 0.02], [s * 0.72, 0.2]], 0.06, 0.05, AMBER, { y: 0.84, z: 0.35, rx: -0.6 }); }
		k.ball(0, 0.95, 0, 0.24, GOLD2);
	}); },
	book: (k) => { k.in({ ry: 0.42, rx: 0.1, rz: -0.08 }, () => {
		k.box(0.06, 0, 0, 1.85, 2.4, 0.5, 0.06, CREAM, { skin: 'soft' });
		k.box(0, 0, 0.3, 2.06, 2.62, 0.16, 0.09, '#27b06a'); k.box(0, 0, -0.3, 2.06, 2.62, 0.16, 0.09, '#1f9a5a');
		k.box(-0.98, 0, 0, 0.2, 2.62, 0.7, 0.09, '#1a7f4a');
		k.box(0.06, 0, 0.36, 1.6, 2.16, 0.08, 0.05, '#3ed088');
		for (const [x, y] of [[-0.5, 0], [0, 0], [0, 0]]) 0;
		const c = '#fff1b8';
		k.ball(0.06, -0.22, 0.42, [0.42, 0.34, 0.12], c); for (const [x, y] of [[-0.46, 0.18], [-0.16, 0.42], [0.28, 0.42], [0.58, 0.18]]) k.ball(x, y, 0.42, [0.15, 0.2, 0.1], c);
		k.slab([[0.55, -1.2], [0.85, -1.2], [0.85, -1.75], [0.7, -1.58], [0.55, -1.75]], 0.03, 0.02, '#ff4d6d', { z: 0.05 });
	}); },
	trade: (k) => {
		const a = [[-1.3, 0.3], [0.35, 0.3], [0.35, 0.78], [1.35, -0.02], [0.35, -0.82], [0.35, -0.34], [-1.3, -0.34]];
		k.puffy(a, 0.25, 0.26, '#38d5ff', { y: 0.72, round: 0.16, ry: -0.2 });
		k.puffy(a, 0.25, 0.26, '#ff9d2e', { y: -0.72, round: 0.16, rz: PI, ry: 0.2 });
	},
	board: (k) => { k.in({ rx: 0.95, rz: 0.55, ry: -0.2 }, () => {
		const s = new T.Shape(); s.moveTo(-0.55, -1.5); s.bezierCurveTo(-0.55, -2, 0.55, -2, 0.55, -1.5); s.lineTo(0.62, 1.2); s.bezierCurveTo(0.62, 2, -0.62, 2, -0.62, 1.2); s.closePath();
		k.slab(s, 0.12, 0.1, '#19c8e8', {}); k.slab(k.poly([[-0.14, -1.6], [0.14, -1.6], [0.14, 1.5], [-0.14, 1.5]], 0.1), 0.38, 0.02, GOLD2, {});
		for (const y of [-1.05, 0.95]) { k.disc(0, y, -0.28, 0.4, 0.3, '#7b6cff'); k.ball(0, y, -0.55, [0.34, 0.34, 0.3], '#a9f7ff', { skin: 'glow' }); }
	});
	for (const [x, y, l] of [[-1.7, 0.75, 0.6], [-1.75, 0.2, 0.9], [-1.4, -0.95, 0.6]]) k.tube([[x, y, 0], [x + l, y, 0]], 0.07, '#e9fbff', { skin: 'glow' }); },
	fish: (k) => { k.in({ ry: 0.3, rz: 0.12 }, () => {
		k.ball(-0.15, 0, 0, [1.35, 0.92, 0.62], '#2fa8ff'); k.ball(-0.3, -0.26, 0.05, [1.08, 0.62, 0.6], '#d9f3ff');
		k.slab([[0.95, 0], [1.75, 0.95], [1.62, 0.1], [1.85, -0.85]], 0.1, 0.1, '#ff9d2e', { round: 0.2 });
		k.slab([[-0.5, 0.65], [0.05, 1.42], [0.75, 0.5]], 0.08, 0.09, '#ff9d2e', { round: 0.18 });
		k.slab([[0.1, -0.12], [0.75, -0.55], [0.5, 0.12]], 0.06, 0.07, '#ff9d2e', { z: 0.62, round: 0.12 });
		k.ball(-0.86, 0.18, 0.46, [0.26, 0.28, 0.14], WHITE); k.ball(-0.92, 0.17, 0.58, [0.15, 0.18, 0.08], INK); k.ball(-0.98, 0.26, 0.65, 0.05, WHITE, { skin: 'glow' });
		for (const x of [0.15, 0.55]) k.tube([[x, 0.62, 0.42], [x + 0.16, 0.2, 0.6], [x, -0.2, 0.62]], 0.05, '#1c84e0');
	}); },
	swirl: (k) => {
		for (let arm = 0; arm < 3; arm++) { const pts = []; for (let i = 0; i <= 22; i++) { const a = arm * PI * 2 / 3 + i * 0.17, r = 0.2 + i * 0.055; pts.push([Math.cos(a) * r, Math.sin(a) * r, -i * 0.012]); } k.tube(pts, 0.2, ['#a03dff', '#ff5fc6', '#5a6bff'][arm]); }
		k.ball(0, 0, 0.1, 0.4, '#ffe6ff', { skin: 'glow' }); k.disc(0, 0, -0.35, 1.12, 0.1, '#3d1a7a', {});
		for (const [x, y] of [[1.2, 1.05], [-1.3, 0.8], [0.9, -1.25]]) k.slab(k.star(4, 0.26, 0.08), 0.02, 0.02, WHITE, { x, y, z: 0.3, skin: 'glow' });
	},
	charm: (k) => {
		k.ring(0, -0.32, 0, 0.98, 0.17, GOLD, { skin: 'metal' });
		k.in({ y: 0.95, rx: 0.5, s: 0.72 }, () => cutGem(k, '#ff3f8e', '#ffd0e2', {}));
		for (const s of [-1, 1]) k.ball(s * 0.5, 0.52, 0.05, 0.16, GOLD2, { skin: 'metal' });
	},
	trophy: (k) => {
		k.turned([[0, -0.35, 0], [0.32, -0.3, 0.1], [0.95, 0.25, 0.5], [1.02, 1.2], [0.86, 1.2], [0.78, 0.4, 0.3], [0, 0.0, 0]], GOLD, { skin: 'metal' });
		k.ring(0, 1.2, 0, 0.96, 0.1, GOLD2, { rx: PI / 2, skin: 'metal' });
		for (const s of [-1, 1]) k.tube([[s * 0.92, 0.98, 0], [s * 1.45, 0.95, 0], [s * 1.38, 0.3, 0], [s * 0.72, 0.05, 0]], 0.11, GOLD, { skin: 'metal' });
		k.turned([[0.4, -0.95], [0.16, -0.7], [0.16, -0.35], [0.4, -0.25]], AMBER, { skin: 'metal' });
		k.cyl(0, -1.0, 0, 0.62, 0.22, GOLD2, { skin: 'metal' }); k.box(0, -1.36, 0, 1.65, 0.52, 1.1, 0.1, '#6b45c9'); k.box(0, -1.36, 0.55, 0.8, 0.28, 0.06, 0.05, GOLD2, { skin: 'metal' });
		star5(k, 0.44, '#fff0a8', { y: 0.55, z: 0.92, rx: -0.1 });
	},
	heart: (k) => { k.puffy(heart(1.15), 0.2, 0.42, '#ff355f', { crease: 2, ry: -0.15 }); k.ball(-0.62, 0.62, 0.46, [0.27, 0.15, 0.06], '#ffd6df', { rz: 0.7, skin: 'glow' }); },
	flag: (k) => {
		k.cyl(-1.12, -0.1, 0, 0.1, 3.1, '#e8d9c0', {}); k.ball(-1.12, 1.55, 0, 0.21, GOLD, { skin: 'metal' });
		const wave = (x) => Math.sin(x * 2.1 + 0.4) * 0.16;
		for (let i = 0; i < 4; i++) for (let j = 0; j < 3; j++) { const x = -0.76 + i * 0.56, y = 1.12 - j * 0.56 - i * 0.03; k.box(x, y + wave(x) * 0.6, wave(x), 0.575, 0.575, 0.16, 0.03, (i + j) % 2 ? WHITE : '#2a2440', { ry: -Math.cos(x * 2.1 + 0.4) * 0.3 }); }
	},
	medal1: medal('#d07a3e', '#8a4a20', '#ffc08a'), medal2: medal('#b9c6e6', '#6c7aa8', '#f4f8ff'), medal3: medal('#ffb21c', AMBER, '#ffe98a'), medal4: medal('#38cfe8', '#1580a8', '#d2fbff'),
	glass: (k) => {
		const s = { skin: 'gem' };
		for (const [x, y, z, sx, sy, sz, r, c] of [[-0.45, -0.5, 0.2, 1, 0.62, 0.6, 0.25, '#22c7a4'], [0.62, -0.2, -0.1, 0.78, 0.6, 0.55, -0.4, '#2f9dff'], [-0.1, 0.5, 0, 0.66, 0.5, 0.5, 0.15, '#8af2c8']]) { k.ball(x, y, z, [sx, sy, sz], c, { rz: r }); k.ball(x - sx * 0.35, y + sy * 0.45, z + sz * 0.8, [sx * 0.24, sy * 0.12, 0.04], WHITE, { rz: r + 0.5, skin: 'glow' }); }
	},
	dust: (k) => {
		k.turned([[0, -1.2, 0], [0.85, -1.2, 0.3], [1.02, -0.2, 0.6], [0.62, 0.5, 0.2], [0.62, 0.75], [0, 0.75, 0]], '#efe4ff', { skin: 'glass', order: 5 });
		k.turned([[0, -1.12, 0], [0.78, -1.12, 0.3], [0.94, -0.3, 0.4], [0.86, 0.05, 0.05], [0, 0.18, 0]], '#9b3dff', { skin: 'juice' });
		for (const [x, y, z, r, c] of [[-0.4, -0.5, 0.75, 0.13, '#ffb3f6'], [0.35, -0.75, 0.75, 0.1, WHITE], [0.4, -0.2, 0.75, 0.14, '#ff8be8'], [-0.1, -0.85, 0.82, 0.08, WHITE]]) k.ball(x, y, z, r, c, { skin: 'glow' });
		k.cyl(0, 0.9, 0, 0.66, 0.36, WOOD, { skin: 'soft' }); k.ring(0, 0.66, 0, 0.66, 0.08, GOLD, { rx: PI / 2, skin: 'metal' });
		for (const [x, y, r] of [[-1.05, 0.85, 0.2], [1.1, 0.7, 0.26], [0.85, 1.35, 0.16]]) k.slab(k.star(4, r * 1.6, r * 0.45), 0.03, 0.03, '#ff9df0', { x, y, z: 0.2, skin: 'glow' });
	},
	bits: (k) => { star5(k, 1.0, '#ffc21f', { x: -0.42, y: 0.3, rz: 0.3 }); star5(k, 0.62, '#ff8a3d', { x: 0.85, y: -0.72, z: 0.3, rz: -0.35 }); star5(k, 0.4, '#ffe88a', { x: 0.95, y: 0.72, rz: 0.2 }); star5(k, 0.34, '#ffe88a', { x: -0.95, y: -1.0, z: 0.1, rz: -0.2 }); },
	teeth: (k) => {
		const s = new T.Shape(); s.moveTo(0, 0.85); s.bezierCurveTo(0.35, 1.2, 1.15, 1.15, 1.12, 0.35); s.bezierCurveTo(1.1, -0.2, 0.85, -0.6, 0.78, -1.1); s.bezierCurveTo(0.72, -1.55, 0.35, -1.5, 0.28, -1.0); s.bezierCurveTo(0.22, -0.5, -0.22, -0.5, -0.28, -1.0); s.bezierCurveTo(-0.35, -1.5, -0.72, -1.55, -0.78, -1.1); s.bezierCurveTo(-0.85, -0.6, -1.1, -0.2, -1.12, 0.35); s.bezierCurveTo(-1.15, 1.15, -0.35, 1.2, 0, 0.85);
		k.slab(s, 0.3, 0.34, '#fff3d8', { crease: 2, ry: -0.25 }); k.ball(-0.45, 0.55, 0.52, [0.26, 0.14, 0.05], WHITE, { rz: 0.5, skin: 'glow' });
	},
	c_clover: jewel(GOLD, GOLD2, (k) => clover(k, 0.72, { y: 0.12 })),
	c_fang: jewel('#e08a4e', '#ffc79a', (k) => { for (const s of [-1, 1]) { const f = new T.Shape(); f.moveTo(s * 0.16, 0.5); f.bezierCurveTo(s * 0.1, -0.1, s * 0.05, -0.55, s * 0.32, -0.86); f.bezierCurveTo(s * 0.75, -0.5, s * 0.82, 0.05, s * 0.72, 0.5); f.closePath(); k.puffy(f, 0.1, 0.2, '#fff2d6', { z: 0.05 }); } k.box(0, 0.5, 0.12, 1.6, 0.42, 0.42, 0.18, '#ff4b6a'); }),
	c_whistle: jewel(GOLD, GOLD2, (k) => { k.disc(-0.2, -0.16, 0.1, 0.54, 0.44, '#2fb0ff', { r: 0.1 }); k.box(0.28, 0.2, 0.1, 1.0, 0.36, 0.42, 0.08, '#2fb0ff'); k.disc(-0.2, -0.16, 0.33, 0.24, 0.08, '#0d4f8c'); k.box(0.12, 0.33, 0.3, 0.26, 0.12, 0.14, 0.03, '#0d4f8c'); }),
	c_prism: jewel(SILVER, WHITE, (k) => { k.in({ s: 0.62, y: 0.06, rx: 0.42 }, () => cutGem(k, '#25a5ff', '#bfeaff', {})); }),
	c_feather: jewel(SILVER, WHITE, (k) => { k.in({ rz: -0.5 }, () => { const s = new T.Shape(); s.moveTo(0, -0.75); s.bezierCurveTo(-0.55, -0.3, -0.5, 0.55, 0, 0.98); s.bezierCurveTo(0.5, 0.55, 0.55, -0.3, 0, -0.75); k.slab(s, 0.05, 0.12, '#66e3ff', { crease: 2 }); k.tube([[0, -1.0, 0.1], [0, 0.8, 0.12]], 0.05, WHITE); for (let i = 0; i < 3; i++) for (const q of [-1, 1]) k.tube([[0, -0.35 + i * 0.36, 0.13], [q * 0.28, -0.08 + i * 0.34, 0.09]], 0.03, '#d5f8ff'); }); }),
	c_scarab: jewel(GOLD, GOLD2, (k) => { k.ball(0, -0.18, 0.1, [0.52, 0.62, 0.3], '#18b7a0'); k.ball(0, 0.48, 0.1, [0.34, 0.24, 0.22], '#7a3fd0'); k.tube([[0, 0.3, 0.4], [0, -0.75, 0.32]], 0.04, '#0b6b60'); for (const s of [-1, 1]) for (let i = 0; i < 3; i++) k.tube([[s * 0.4, 0.15 - i * 0.3, 0.1], [s * 0.78, 0.28 - i * 0.36, 0.05]], 0.06, '#7a3fd0'); k.ball(-0.18, 0.05, 0.4, [0.12, 0.2, 0.05], '#b8fff2', { rz: -0.3, skin: 'glow' }); }),
	c_knuckle: jewel('#cc8a5c', '#ffd2ad', (k) => { for (let i = 0; i < 4; i++) k.ball(-0.45 + i * 0.3, 0.3, 0.12, [0.18, 0.3, 0.26], '#ffc79a'); k.box(0, -0.2, 0.1, 1.25, 0.72, 0.5, 0.2, '#ffb987'); k.ball(0.5, -0.12, 0.32, [0.2, 0.4, 0.2], '#ffc79a', { rz: 0.9 }); k.box(0, -0.72, 0.1, 0.9, 0.3, 0.5, 0.1, '#ff4b5f'); }),
	c_echo: jewel('#a25cf0', '#dcb8ff', (k) => { for (let i = 0; i < 3; i++) k.ring(0, 0, 0.05 + i * 0.05, 0.85 - i * 0.28, 0.09, ['#ff5fc6', '#c06bff', '#fff'][i], { skin: 'glow' }); k.ball(0, 0, 0.18, 0.13, WHITE, { skin: 'glow' }); }),
	c_hook: jewel('#45c9ba', '#b7fff4', (k) => { k.tube([[0.28, 0.62, 0.1], [0.28, -0.1, 0.1], [0.2, -0.55, 0.1], [-0.15, -0.68, 0.1], [-0.45, -0.45, 0.1], [-0.45, -0.15, 0.1]], 0.09, '#e6efff', { skin: 'metal' }); k.slab([[-0.45, 0.12], [-0.25, -0.18], [-0.62, -0.18]], 0.06, 0.03, '#e6efff', { z: 0.1, skin: 'metal' }); k.ball(0.28, 0.75, 0.1, 0.17, '#ff4b5f'); }),
	c_comet: jewel('#e58a48', '#ffd0a0', (k) => { k.in({ rz: -PI / 4 }, () => { k.puffy(flame(0.62), 0.08, 0.12, '#ff6a2a', { y: 0.12, crease: 2 }); k.puffy(flame(0.4), 0.2, 0.08, '#ffd34d', { y: -0.05, crease: 2 }); }); k.ball(-0.28, -0.28, 0.24, 0.36, '#fff3c0', { skin: 'glow' }); }),
	c_bell: jewel(GOLD, GOLD2, (k) => { k.turned([[0, 0.7, 0], [0.25, 0.66, 0.1], [0.42, 0.1, 0.3], [0.66, -0.4, 0.05], [0.58, -0.5], [0, -0.5, 0]], '#ff6fae', { z: 0.05 }); k.ring(0, -0.38, 0.05, 0.6, 0.06, '#ffd0e4', { rx: PI / 2 }); k.ball(0, -0.6, 0.12, 0.17, GOLD, { skin: 'metal' }); }),
	c_anklet: jewel(SILVER, WHITE, (k) => { k.slab([[-0.4, 0.75], [0.12, 0.75], [0.12, 0.05], [0.62, -0.15], [0.72, -0.55], [-0.5, -0.55]], 0.16, 0.16, '#2fd98a', { round: 0.16, crease: 2 }); k.box(0.1, -0.68, 0.05, 1.3, 0.16, 0.4, 0.06, WHITE); for (let i = 0; i < 3; i++) k.slab([[-0.45, 0.1], [-0.95 + i * 0.06, 0.28], [-0.42, -0.12]], 0.05, 0.04, '#c9ffe6', { y: 0.4 - i * 0.28, z: 0.1 }); }),
	pearl: (k) => {
		const shell = (rx, y, c, r) => k.in({ y, rx }, () => { for (let i = -3; i <= 3; i++) k.tube([[0, 0, 0], [Math.sin(i * 0.36) * 0.8, 0.16, Math.cos(i * 0.36) * 0.75], [Math.sin(i * 0.36) * 1.4, 0, Math.cos(i * 0.36) * 1.3]], 0.23, i % 2 ? c : r); });
		k.in({ rx: 0.5 }, () => { shell(0, -0.75, '#ff7fae', '#ffa3c6'); k.in({ z: -0.1 }, () => shell(-1.25, -0.6, '#ffa3c6', '#ffc4da')); });
		k.ball(0, -0.05, 0.65, 0.56, '#f7f0ff'); k.ball(-0.18, 0.18, 1.14, [0.15, 0.1, 0.05], WHITE, { rz: 0.6, skin: 'glow' });
	},
	gear: (k) => { const pts = []; const n = 8; for (let i = 0; i < n; i++) for (const [d, r] of [[-0.24, 1.0], [-0.15, 1.38], [0.15, 1.38], [0.24, 1.0]]) { const a = (i + d) / n * PI * 2; pts.push([Math.cos(a) * r, Math.sin(a) * r]); } const s = k.poly(pts, 0.07); const h = new T.Path(); h.absarc(0, 0, 0.44, 0, PI * 2, true); s.holes.push(h); k.in({ ry: -0.35, rx: 0.12 }, () => { k.slab(s, 0.3, 0.1, '#b7c3e6', { skin: 'metal' }); k.ring(0, 0, 0.22, 0.72, 0.07, '#7f8dbd', { skin: 'metal' }); }); },
	cart: (k) => { k.in({ ry: -0.42, rx: 0.14 }, () => {
		k.slab([[-0.95, 0.7], [0.95, 0.7], [1.12, -1.35], [-1.12, -1.35]], 0.75, 0.14, '#ff4f9a', { round: 0.14 }); k.slab([[-0.93, 0.72], [0.93, 0.72], [0.99, 0.2], [-0.99, 0.2]], 0.86, 0.1, '#ff86bb', { round: 0.08 });
		for (const z of [-0.3, 0.3]) k.tube([[-0.5, 0.45, z], [-0.48, 1.15, z], [0, 1.45, z], [0.48, 1.15, z], [0.5, 0.45, z]], 0.09, '#fff0f8');
		star5(k, 0.52, GOLD2, { y: -0.5, z: 0.55 });
	}); },
	clover: (k) => clover(k, 1.2, { ry: -0.15 }),
	crown: (k) => crown(k, { rx: 0.3 }),
	dice: (k) => die(k, 1, '#ffffff', '#2b2350', DICE),
	dice2: (k) => { die(k, 0.78, '#ffffff', '#2b2350', { ...DICE, x: -0.55, y: -0.35 }, [5, 3, 1]); die(k, 0.62, '#ffc21f', '#6b3200', { rx: 0.35, ry: 0.5, rz: 0.3, x: 0.95, y: 0.68, z: -0.4 }, [3, 6, 2]); },
	chest: (k) => { k.in({ ry: -0.42, rx: 0.2 }, () => {
		k.box(0, -0.55, 0, 2.5, 1.15, 1.6, 0.08, '#b5652c'); for (let i = -1; i <= 1; i++) k.box(0, -0.55 + i * 0.36, 0.8, 2.4, 0.05, 0.06, 0.02, WOOD2);
		k.in({ y: 0.02 }, () => { const s = new T.Shape(); s.moveTo(-0.8, 0); s.absarc(0, 0, 0.8, PI, 0, true); s.closePath(); k.slab(s, 2.36, 0.07, '#cf7a38', { ry: PI / 2 }); for (const x of [-0.92, 0.92]) k.slab((() => { const q = new T.Shape(); q.moveTo(-0.88, 0); q.absarc(0, 0, 0.88, PI, 0, true); q.closePath(); return q; })(), 0.3, 0.05, GOLD, { x, ry: PI / 2, skin: 'metal' }); });
		for (const x of [-0.92, 0.92]) k.box(x, -0.55, 0, 0.36, 1.2, 1.74, 0.06, GOLD, { skin: 'metal' });
		k.box(0, 0, 0, 2.6, 0.18, 1.74, 0.06, GOLD, { skin: 'metal' }); k.box(0, -0.08, 0.9, 0.62, 0.7, 0.22, 0.12, GOLD2, { skin: 'metal' }); k.disc(0, -0.02, 1.02, 0.12, 0.06, INK); k.box(0, -0.2, 1.02, 0.1, 0.24, 0.06, 0.03, INK);
	}); },
	bag: (k) => {
		k.ball(0, -0.3, 0, [1.2, 1.12, 0.85], '#d9793a', { skin: 'soft' }); k.box(0, -0.62, 0.72, 1.35, 0.9, 0.4, 0.18, '#f0a05a', { skin: 'soft' }); k.box(0, -0.3, 0.86, 1.42, 0.28, 0.3, 0.1, '#b85a24', { skin: 'soft' });
		k.box(0, -0.44, 1.02, 0.3, 0.34, 0.12, 0.06, GOLD2, { skin: 'metal' }); k.turned([[0.42, 0.7], [0.72, 1.15, 0.1], [0.5, 1.3], [0, 1.2, 0]], '#b85a24', { skin: 'soft' }); k.ring(0, 0.78, 0, 0.5, 0.12, GOLD, { rx: PI / 2, skin: 'metal' });
	},
	home: (k) => { k.in({ ry: -0.45, rx: 0.14 }, () => {
		k.box(0, -0.7, 0, 1.9, 1.35, 1.6, 0.06, '#fff0d2', { skin: 'soft' }); k.slab([[-1.38, -0.05], [0, 1.2], [1.38, -0.05]], 1.75, 0.13, '#ff4b5f', { round: 0.14 });
		k.box(0.05, -0.92, 0.82, 0.58, 0.92, 0.12, 0.08, '#a8622f'); k.ball(0.22, -0.92, 0.92, 0.06, GOLD2); k.disc(0, 0.32, 1.02, 0.25, 0.08, '#8fe0ff'); k.ring(0, 0.32, 1.05, 0.25, 0.05, WHITE); k.box(0.72, 0.85, -0.2, 0.34, 0.8, 0.34, 0.05, '#c76b4a'); k.box(0, -1.42, 0, 2.3, 0.2, 2.0, 0.08, '#5fd44f', { skin: 'soft' });
	}); },
	boat: (k) => { k.in({ ry: -0.3 }, () => {
		k.slab([[-1.5, -0.45], [1.6, -0.45], [1.1, -1.25], [-1.05, -1.25]], 0.7, 0.2, '#c9622f', { round: 0.22, crease: 1.2 }); k.box(0.02, -0.46, 0, 2.95, 0.18, 1.12, 0.08, '#ffd9a0');
		k.cyl(0, 0.55, 0, 0.08, 2.1, WOOD, {}); k.slab((() => { const s = new T.Shape(); s.moveTo(-0.12, 1.5); s.bezierCurveTo(-1.1, 0.9, -1.4, 0.2, -1.35, -0.15); s.lineTo(-0.12, -0.15); s.closePath(); return s; })(), 0.05, 0.05, '#ffffff', { skin: 'soft' }); k.slab((() => { const s = new T.Shape(); s.moveTo(0.14, 1.25); s.bezierCurveTo(0.8, 0.8, 1.1, 0.3, 1.08, -0.1); s.lineTo(0.14, -0.1); s.closePath(); return s; })(), 0.05, 0.05, '#ff4b5f', { skin: 'soft' });
		star5(k, 0.26, GOLD2, { x: -0.6, y: 0.35, z: 0.1 }); k.slab([[0.05, 1.95], [0.6, 1.75], [0.05, 1.55]], 0.03, 0.03, '#2fa8ff');
	}); for (let i = -2; i <= 2; i++) k.ball(i * 0.62, -1.32, 0.5, [0.42, 0.2, 0.3], i % 2 ? '#8fe0ff' : '#dff7ff'); },
	mail: (k) => { k.in({ rz: 0.12, ry: -0.25 }, () => {
		k.box(0, 0, 0, 2.9, 2.0, 0.14, 0.07, '#fff8e8', { skin: 'soft' }); k.box(0.52, 0, 0.06, 1.6, 1.68, 0.08, 0.05, '#58c4ff'); k.ball(0.62, -0.75, 0.06, [0.72, 0.5, 0.1], '#4fd05a'); k.ball(0.1, -0.85, 0.08, [0.5, 0.3, 0.1], '#36b84c'); k.disc(0.98, 0.45, 0.12, 0.2, 0.05, GOLD2, { skin: 'glow' });
		k.box(-0.92, 0.5, 0.08, 0.62, 0.66, 0.06, 0.04, '#ff4b5f'); k.puffy(heart(0.2), 0.03, 0.04, WHITE, { x: -0.92, y: 0.48, z: 0.13, crease: 2 }); for (let i = 0; i < 3; i++) k.box(-0.92, -0.15 - i * 0.28, 0.08, 0.72 - (i === 2 ? 0.24 : 0), 0.09, 0.04, 0.03, '#a79cc8');
	}); },
	clock: (k) => { k.in({ ry: -0.25 }, () => {
		for (const s of [-1, 1]) { k.ball(s * 0.88, 1.12, 0, [0.46, 0.36, 0.36], GOLD, { rz: s * -0.7, skin: 'metal' }); k.tube([[s * 0.7, -0.9, 0], [s * 1.0, -1.4, 0.05]], 0.13, '#5a4bd6'); }
		k.disc(0, 0, 0, 1.25, 0.55, '#7a63ff', { r: 0.14 }); k.disc(0, 0, 0.2, 0.98, 0.26, '#fffdf4', { r: 0.03 }); for (let i = 0; i < 12; i++) { const a = i / 12 * PI * 2; k.ball(Math.cos(a) * 0.8, Math.sin(a) * 0.8, 0.34, i % 3 ? 0.045 : 0.085, INK); }
		k.tube([[0, 0, 0.38], [0, 0.6, 0.38]], 0.07, INK); k.tube([[0, 0, 0.4], [0.42, -0.2, 0.4]], 0.07, '#ff4b5f'); k.ball(0, 0, 0.42, 0.11, INK); k.cyl(0, 1.36, 0, 0.14, 0.24, GOLD2, { skin: 'metal' });
	}); },
	t_fly: (k) => { for (let i = 0; i < 4; i++) k.puffy((() => { const s = new T.Shape(); const L = 2.35 - i * 0.42; s.moveTo(0, -0.3); s.bezierCurveTo(L * 0.4, -0.42, L * 0.95, -0.22, L, 0.18); s.bezierCurveTo(L * 0.8, 0.34, L * 0.3, 0.36, 0, 0.3); return s; })(), 0.08, 0.24, i % 2 ? '#a9e2ff' : '#ffffff', { x: -1.05, y: 0.35 - i * 0.44, z: -i * 0.1 + 0.2, rz: 0.62 - i * 0.24, crease: 2 }); k.ball(-1.0, -0.2, 0.2, [0.42, 0.95, 0.35], '#56c0ff', { rz: -0.15 }); },
	t_swim: (k) => { k.puffy(drop(1), 0.2, 0.36, '#1f97ff', { y: 0.25, crease: 2 }); k.ball(-0.4, 0, 0.52, [0.14, 0.32, 0.05], '#d5f0ff', { rz: -0.25, skin: 'glow' }); for (let i = -1; i <= 1; i++) k.ball(i * 0.85, -1.05, 0.35, [0.58, 0.34, 0.4], i ? '#7ed6ff' : '#e9f9ff'); },
	t_dig: (k) => { k.in({ rz: -0.72 }, () => { k.cyl(0, 0.55, 0, 0.13, 1.9, WOOD, {}); k.tube([[-0.42, 1.75, 0], [0.42, 1.75, 0]], 0.13, '#ff5b4a'); k.tube([[-0.42, 1.75, 0], [0, 1.4, 0], [0.42, 1.75, 0]], 0.09, '#d94436'); k.slab([[-0.6, -0.35], [0.6, -0.35], [0.62, -1.05], [0, -1.75], [-0.62, -1.05]], 0.06, 0.12, '#c4d0f0', { round: 0.2, skin: 'metal' }); k.tube([[0, -0.3, 0.1], [0, -1.15, 0.12]], 0.07, '#8d9ac4', { skin: 'metal' }); }); },
	t_run: (k) => bolt(k, 1.15, '#ffc21f', { ry: -0.3 }),
	t_lift: (k) => { k.in({ rz: 0.35, ry: -0.35 }, () => { k.cyl(0, 0, 0, 0.17, 2.4, '#c4d0f0', { rz: PI / 2, skin: 'metal' }); for (const s of [-1, 1]) { k.cyl(s * 0.78, 0, 0, 0.92, 0.42, '#ff4b5f', { rz: PI / 2, r: 0.12 }); k.cyl(s * 1.2, 0, 0, 0.66, 0.36, '#c22a45', { rz: PI / 2, r: 0.1 }); k.cyl(s * 1.48, 0, 0, 0.2, 0.24, '#8d9ac4', { rz: PI / 2, skin: 'metal' }); } }); },
	t_think: (k) => { k.ball(0, 0.45, 0, 1.08, '#ffc91f', { skin: 'juice' }); k.turned([[0, -0.45, 0], [0.55, -0.45], [0.74, -0.02], [0, 0, 0]], '#ffb400', { skin: 'juice' }); k.ball(-0.42, 0.85, 0.85, [0.24, 0.14, 0.08], WHITE, { rz: 0.7, skin: 'glow' }); k.tube([[-0.3, 0.1, 0.95], [-0.15, 0.4, 1.02], [0, 0.12, 1.06], [0.15, 0.4, 1.02], [0.3, 0.1, 0.95]], 0.05, '#e07a00'); for (let i = 0; i < 3; i++) k.cyl(0, -0.62 - i * 0.24, 0, 0.52 - i * 0.05, 0.2, i % 2 ? '#8d9ac4' : '#c4d0f0', { skin: 'metal' }); k.ball(0, -1.32, 0, [0.26, 0.16, 0.26], INK); },
	potionCoins: flask('#ffb21c', '#ffe88a'), potionLuck: flask('#2fce55', '#b4ffb0'), potionPower: flask('#ff3a52', '#ffb0b8'),
	meteor: (k) => { k.in({ rz: -PI / 4 - 0.05 }, () => { k.puffy(flame(1.2), 0.2, 0.3, '#ff6a2a', { y: 0.75, z: -0.3, crease: 2 }); k.puffy(flame(0.82), 0.3, 0.26, '#ffc21f', { y: 0.35, z: -0.15, crease: 2 }); }); k.ball(-0.42, -0.42, 0.1, 0.88, '#7d6bb0', { skin: 'soft' }); for (const [x, y, z, r] of [[-0.75, -0.1, 0.78, 0.2], [-0.2, -0.75, 0.82, 0.25], [-0.05, -0.15, 0.88, 0.13], [-0.95, -0.72, 0.62, 0.14]]) k.ball(x, y, z, [r, r, 0.1], '#5a4a8a', { skin: 'soft' }); },
	lock: (k) => { k.in({ ry: -0.3 }, () => { k.tube([[-0.62, -0.1, 0], [-0.62, 0.7, 0], [-0.35, 1.18, 0], [0.35, 1.18, 0], [0.62, 0.7, 0], [0.62, -0.1, 0]], 0.17, '#c4d0f0', { skin: 'metal' }); k.box(0, -0.6, 0, 2.0, 1.55, 0.85, 0.24, GOLD, { skin: 'metal' }); k.disc(0, -0.45, 0.43, 0.22, 0.08, INK); k.slab([[-0.1, 0], [0.1, 0], [0.16, -0.5], [-0.16, -0.5]], 0.06, 0.02, INK, { y: -0.5, z: 0.43 }); }); },
	// signs
	close: (k) => { for (const s of [-1, 1]) k.box(0, 0, 0, 2.7, 0.72, 0.6, 0.26, WHITE, { rz: s * PI / 4, noshade: true }); },
	check: (k) => k.slab([[-1.2, 0.05], [-0.75, 0.5], [-0.3, 0.05], [0.8, 1.15], [1.25, 0.7], [-0.3, -0.85]], 0.3, 0.14, '#ffffff', { round: 0.12, noshade: true }),
	plus: (k) => { k.box(0, 0, 0, 2.4, 0.78, 0.6, 0.26, WHITE, { noshade: true }); k.box(0, 0, 0, 0.78, 2.4, 0.6, 0.26, WHITE, { noshade: true }); },
	back: (k) => k.slab([[-1.0, 0], [0.75, 1.15], [0.75, -1.15]], 0.3, 0.2, WHITE, { round: 0.3, noshade: true }),
	next: (k) => k.slab([[1.0, 0], [-0.75, 1.15], [-0.75, -1.15]], 0.3, 0.2, WHITE, { round: 0.3, noshade: true }),
	auto: (k) => { for (const t of [0, PI]) k.in({ rz: t }, () => { k.ring(0, 0, 0, 0.95, 0.2, '#4be065', { arc: PI * 0.72, rz: 0.35 }); k.puffy([[-0.56, -0.34], [0.56, -0.34], [0, 0.6]], 0.2, 0.2, '#4be065', { x: Math.cos(0.35 + PI * 0.72) * 0.95 - 0.06, y: Math.sin(0.35 + PI * 0.72) * 0.95 - 0.2, rz: PI * 0.86, round: 0.08 }); }); },
	egg: (k) => { k.turned([[0, -1.3, 0], [0.6, -1.22, 0.3], [1.05, -0.4, 0.7], [0.62, 0.95, 0.7], [0, 1.4, 0]], '#fff4dc', { r: 0.6 }); for (const [x, y, z, r, c] of [[-0.45, 0.35, 0.72, 0.28, '#ff7fae'], [0.45, -0.1, 0.9, 0.32, '#5ec8ff'], [-0.35, -0.65, 0.86, 0.24, '#8be36a'], [0.25, 0.85, 0.55, 0.18, '#ffc21f']]) k.ball(x, y, z, [r, r, 0.12], c, { rx: -y * 0.4, ry: x * 0.9 }); k.ball(-0.42, 0.85, 0.62, [0.2, 0.1, 0.05], WHITE, { rz: 0.7, skin: 'glow' }); },
	ticket: (k) => { k.in({ rz: 0.3, ry: -0.2 }, () => { const s = k.poly([[-1.5, 0.85], [1.5, 0.85], [1.5, -0.85], [-1.5, -0.85]], 0.18); for (const x of [-1.5, 1.5]) { const h = new T.Path(); h.absarc(x * 0.995, 0, 0.26, 0, PI * 2, true); } k.slab(s, 0.12, 0.08, '#ffb21c', {}); k.slab(k.poly([[-1.22, 0.6], [1.22, 0.6], [1.22, -0.6], [-1.22, -0.6]], 0.1), 0.24, 0.03, '#ffd96a', {}); star5(k, 0.5, '#ff4b7a', { z: 0.14 }); for (let i = 0; i < 3; i++) for (const q of [-1, 1]) k.ball(q * 0.92, 0.3 - i * 0.3, 0.14, 0.06, '#c97a00'); }); },
	fire: (k) => { k.puffy(flame(1.05), 0.2, 0.36, '#ff4a1f'); k.puffy(flame(0.66), 0.2, 0.26, '#ffb400', { y: -0.42, z: 0.3 }); k.puffy(flame(0.34), 0.2, 0.14, '#fff3c0', { y: -0.76, z: 0.52, skin: 'glow' }); },
	sound: (k) => { k.puffy([[-1.35, 0.4], [-0.8, 0.4], [-0.1, 1.05], [-0.1, -1.05], [-0.8, -0.4], [-1.35, -0.4]], 0.2, 0.24, WHITE, { round: 0.14 }); for (const r of [0.55, 1.05]) k.ring(0.05, 0, 0, r, 0.13, '#4bd2ff', { arc: PI * 0.6, rz: -PI * 0.3 }); },
	music: (k) => { for (const [x, y] of [[-0.75, -0.85], [0.75, -0.6]]) k.ball(x, y, 0, [0.48, 0.36, 0.3], '#a85bff', { rz: 0.35 }); k.tube([[-0.36, -0.8, 0], [-0.36, 1.0, 0]], 0.11, '#a85bff'); k.tube([[1.14, -0.55, 0], [1.14, 1.25, 0]], 0.11, '#a85bff'); k.slab([[-0.46, 0.85], [-0.46, 1.3], [1.24, 1.55], [1.24, 1.1]], 0.12, 0.07, '#c98bff', { round: 0.05 }); },
	eye: (k) => { const s = new T.Shape(); s.moveTo(-1.45, 0); s.bezierCurveTo(-0.7, 1.15, 0.7, 1.15, 1.45, 0); s.bezierCurveTo(0.7, -1.15, -0.7, -1.15, -1.45, 0); k.slab(s, 0.1, 0.16, WHITE, { crease: 2 }); k.disc(0, 0, 0.2, 0.62, 0.12, '#2fa8ff'); k.disc(0, 0, 0.27, 0.34, 0.1, INK); k.ball(-0.18, 0.2, 0.34, [0.14, 0.12, 0.05], WHITE, { skin: 'glow' }); },
	rebirth: (k) => { for (const t of [0, PI]) k.in({ rz: t }, () => { k.ring(0, 0, 0, 1.15, 0.19, t ? '#ff5fa2' : '#8a5bff', { arc: PI * 0.74, rz: 0.3 }); k.puffy([[-0.54, -0.32], [0.54, -0.32], [0, 0.58]], 0.18, 0.2, t ? '#ff5fa2' : '#8a5bff', { x: Math.cos(0.3 + PI * 0.74) * 1.15 - 0.05, y: Math.sin(0.3 + PI * 0.74) * 1.15 - 0.18, rz: PI * 0.86, round: 0.08 }); }); star5(k, 0.72, '#ffc21f', { z: 0.05 }); },
	bolt: (k) => bolt(k, 1.15, '#35c8ff', { ry: -0.3 }),
	bell: (k) => { k.in({ rz: 0.2 }, () => { k.turned([[0, 1.15, 0], [0.42, 1.1, 0.2], [0.72, 0.2, 0.4], [1.15, -0.75, 0.05], [1.0, -0.9], [0, -0.9, 0]], GOLD, { skin: 'metal' }); k.ring(0, -0.72, 0, 1.08, 0.1, GOLD2, { rx: PI / 2, skin: 'metal' }); k.ball(0, -1.0, 0.1, 0.27, '#c97a00', { skin: 'metal' }); k.ring(0, 1.3, 0, 0.18, 0.08, GOLD2, { skin: 'metal' }); }); },
	info: (k) => { k.ball(0, 0.95, 0, [0.3, 0.3, 0.24], WHITE, { noshade: true }); k.box(0, -0.4, 0, 0.56, 1.7, 0.5, 0.2, WHITE, { noshade: true }); },
	friends: (k) => { for (const [x, z, s, c, h] of [[0.75, -0.5, 0.82, '#2fa8ff', '#ffd9b8'], [-0.5, 0, 1, '#ff5fa2', '#ffe3c8']]) { k.ball(x, 0.62 * s, z, 0.62 * s, h); k.turned([[0, -1.2, 0], [1.0 * s, -1.2, 0.1], [0.9 * s, -0.35, 0.5], [0.35, 0.02, 0.2], [0, 0.05, 0]], c, { x, z }); for (const q of [-1, 1]) k.ball(x + q * 0.2 * s, 0.62 * s, z + 0.58 * s, [0.07, 0.1, 0.05], INK); } },
	target: (k) => { k.in({ ry: -0.35 }, () => { k.disc(0, 0, 0, 1.3, 0.3, '#ff4b5f'); k.disc(0, 0, 0.06, 0.95, 0.3, WHITE); k.disc(0, 0, 0.12, 0.62, 0.3, '#ff4b5f'); k.disc(0, 0, 0.18, 0.28, 0.3, WHITE); }); k.tube([[0.1, 0.05, 0.4], [1.2, 1.1, 0.9]], 0.07, WOOD); k.slab([[1.05, 0.95], [1.55, 1.05], [1.7, 1.5], [1.3, 1.45]], 0.05, 0.04, GOLD2, { z: 0.95 }); },
};

// drawn on a pale ground instead of ink, because one looks through them
for (const n of ['potionCoins', 'potionLuck', 'potionPower', 'dust']) ICONS[n].pale = true;
