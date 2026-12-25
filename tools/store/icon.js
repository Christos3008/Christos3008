// The square icon of the game. It has to be clear at 150 x 150, so: one face, one thing, strong colours, no words.
import { S, M } from './brush.js';
export default ({ back, glow, twinkle, pic, ground, rnd, x }) => {
	const bits = (n, col) => { for (let i = 0; i < n; i++) { const a = rnd() * 6.28, r = 330 + rnd() * 200; twinkle(M + Math.cos(a) * r, M + Math.sin(a) * r * 0.95, 18 + rnd() * 34, col, 0.9); } };
	const frame = (a, b) => { const g = x.createLinearGradient(0, 0, 0, S); g.addColorStop(0, a); g.addColorStop(1, b); x.strokeStyle = g; x.lineWidth = 26; x.strokeRect(13, 13, S - 26, S - 26); };
	return {
		husky: async () => { back('#ffe98a', '#ff4f8a', '#fff8d0', { rays: 14, at: [M, 440] }); glow(M, 420, 540, '#fff6c0', 0.9); bits(16, '#ffffff'); await pic('huskyface', 500, 700, 1500, { halo: '#ffffff' }); await pic('star', 205, 815, 400, { rot: -14, halo: '#fff6c0' }); frame('#fff6c0', '#ff8ac0'); },
		sprout: async () => { back('#a8f4ff', '#1a5ae0', '#ffffff', { rays: 14, at: [M, 440] }); glow(M, 420, 540, '#ffffff', 0.8); bits(14, '#fff6b0'); await pic('sproutface', 530, 610, 1260, { halo: '#ffffff' }); await pic('star', 795, 800, 370, { rot: 14, halo: '#fff6c0' }); frame('#ffffff', '#8ae0ff'); },
		dragon: async () => { back('#e0a8ff', '#3a10b0', '#ffe0ff', { rays: 14, at: [M, 380] }); glow(M, 380, 560, '#ffd8ff', 0.9); bits(16, '#ffffff'); await pic('infernal', 600, 470, 1180, { halo: '#ffd23c' }); await pic('sproutface', 330, 770, 760, { halo: '#ffffff' }); await pic('star', 845, 835, 320, { rot: 12, halo: '#fff6c0' }); frame('#ffe0ff', '#b06bff'); },
		penguin: async () => { back('#a8f0ff', '#6a28e0', '#ffffff', { rays: 14, at: [M, 440] }); glow(M, 420, 540, '#ffffff', 0.85); bits(16, '#ffffff'); await pic('penguinface', 520, 620, 1240, { halo: '#ffffff' }); await pic('star', 200, 815, 400, { rot: -14, halo: '#fff6c0' }); frame('#ffffff', '#a88aff'); },
	};
};
