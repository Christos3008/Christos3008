// Toys that only the store pictures need, made like the icons in tools/art/icons.js.
const PI = Math.PI, GOLD = '#ffc12b', GOLD2 = '#ffdd55', WHITE = '#ffffff';
export default {
	rocketboard: (k) => { k.in({ rz: 0.42, ry: -0.5, rx: 0.16 }, () => {
		k.cyl(-0.15, 0, 0, 0.62, 3.0, '#f4f7ff', { rz: PI / 2 });
		k.turned([[0.62, 0, 0], [0.56, 0.5, 0.3], [0.3, 1.0, 0.3], [0, 1.25, 0]], '#ff4456', { x: 1.3, rz: -PI / 2 });
		k.ring(1.28, 0, 0, 0.62, 0.07, '#c4d0f0', { ry: PI / 2, skin: 'metal' });
		k.box(-0.15, 0.66, 0, 2.6, 0.2, 1.15, 0.09, '#46558f'); for (const s of [-0.7, 0.4]) k.box(s - 0.05, 0.78, 0, 0.34, 0.08, 0.9, 0.04, GOLD2);
		for (const z of [-1, 1]) k.in({ x: -1.2, z: z * 0.55, rx: z * -1.25 }, () => k.slab([[0.75, 0], [-0.55, 0], [-0.75, 1.05], [-0.3, 1.05]], 0.12, 0.08, '#ff4456', { round: 0.14 }));
		k.cyl(-1.8, 0, 0, 0.5, 0.42, '#5a6284', { rz: PI / 2, r1: 0.62, skin: 'metal' });
		k.turned([[0, 1.75, 0], [0.38, 0.7, 0.4], [0.5, 0.2, 0.2], [0.3, 0, 0], [0, 0, 0]], '#ff8a1f', { x: -1.95, rz: PI / 2, skin: 'glow' });
		k.turned([[0, 1.1, 0], [0.24, 0.45, 0.3], [0.3, 0.1, 0.1], [0, 0, 0]], '#fff08a', { x: -1.98, rz: PI / 2, z: 0.32, skin: 'glow' });
		for (const x of [-0.75, 0, 0.72]) k.disc(x, -0.08, 0.6, 0.17, 0.12, '#38c8ff');
	}); },
	carpet: (k) => { k.in({ rx: 0.62, ry: -0.62, rz: 0.1 }, () => {
		const wave = (t) => Math.sin(t * 2.1) * 0.26, N = 44, L = 3.9;
		for (const [w, lift, c] of [[2.5, 0, '#d3244a'], [2.06, 0.035, GOLD2], [1.72, 0.07, '#8f1c6a']]) for (let i = 0; i < N; i++) { const a = -L / 2 + (i + 0.5) * L / N * (w === 2.5 ? 1 : w === 2.06 ? 0.93 : 0.86), s = Math.cos(a * 2.1) * 0.26 * 2.1; k.box(a, wave(a) + lift, 0, L / N * 1.5, 0.15, w, 0.05, c, { rz: Math.atan(s), noshade: lift > 0 }); }
		for (const [x, r] of [[-0.95, 0.3], [0, 0.48], [0.95, 0.3]]) { k.in({ x, y: wave(x) + 0.16, rz: Math.atan(Math.cos(x * 2.1) * 0.546), rx: -PI / 2 }, () => k.slab(k.star(4, r, r * 0.5), 0.03, 0.03, GOLD2, { round: 0.03 })); }
		for (const s of [-1, 1]) for (let i = -3; i <= 3; i++) { const x = s * L / 2; k.ball(x + s * 0.1, wave(x) - 0.02, i * 0.37, 0.11, GOLD); k.tube([[x + s * 0.12, wave(x) - 0.04, i * 0.37], [x + s * 0.3, wave(x) - 0.16, i * 0.37], [x + s * 0.4, wave(x) - 0.4, i * 0.37]], 0.075, GOLD2); }
	}); },
	vault: (k) => { k.in({ ry: -0.42, rx: 0.14 }, () => {
		k.box(0, 0, 0, 2.7, 2.6, 1.9, 0.2, '#8b98c4', { skin: 'metal' }); k.box(0, 0, 0.72, 2.36, 2.26, 0.62, 0.14, '#5c689a', { skin: 'metal' });
		for (const x of [-0.8, 0.8]) k.box(x, -1.4, 0, 0.55, 0.3, 1.4, 0.08, '#46517e');
		k.disc(0, 0, 1.05, 0.98, 0.3, '#c9d3f2', { skin: 'metal' }); k.ring(0, 0, 1.2, 0.86, 0.1, GOLD, { skin: 'metal' });
		for (let i = 0; i < 8; i++) { const a = i / 8 * PI * 2 + PI / 8; k.ball(Math.cos(a) * 0.62, Math.sin(a) * 0.62, 1.2, 0.09, GOLD2, { skin: 'metal' }); }
		k.ring(0, 0, 1.42, 0.42, 0.085, GOLD, { skin: 'metal' }); for (const a of [0, PI / 3, PI * 2 / 3]) k.box(0, 0, 1.42, 1.18, 0.13, 0.13, 0.06, GOLD2, { rz: a + 0.2, skin: 'metal' }); k.ball(0, 0, 1.48, 0.17, '#ff5a78');
		for (const y of [-0.75, 0.75]) k.cyl(-1.3, y, 0.8, 0.13, 0.5, GOLD, { skin: 'metal' });
	}); },
	starcoin: (k) => { k.in({ ry: -0.35, rx: 0.12 }, () => { k.disc(0, 0, 0, 1.4, 0.42, '#8a4dff'); k.ring(0, 0, 0.14, 1.24, 0.16, '#c79bff'); k.slab(k.star(5, 0.95, 0.45), 0.18, 0.13, GOLD2, { z: 0.26, round: 0.08, crease: 2 }); }); },
	play: (k) => { k.disc(0, 0, 0, 1.35, 0.4, '#ff3f62'); k.ring(0, 0, 0.14, 1.2, 0.14, '#ff8ea0'); k.puffy([[-0.45, 0.72], [-0.45, -0.72], [0.82, 0]], 0.3, 0.24, WHITE, { z: 0.3, round: 0.16, noshade: true }); },
};
