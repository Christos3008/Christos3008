// The big pictures on the game's page, 1920 x 1080. The backgrounds are views of the real islands, the pets are the real models,
// and every "1 in X" is the true chance on that island without any luck.
const W = 1920, H = 1080;
export default ({ glow, twinkle, pic, ground, word, band, rnd, x, GOLD, GREEN, BLUE, PINK, WHITE, FIRE, LILAC }) => {
	const view = async (load, { zoom = 1, dx = 0, dy = 0, flip = false } = {}) => { x.save(); x.filter = 'saturate(1.22) contrast(1.06) blur(1.6px)'; await pic(load, W / 2 + dx, H / 2 + dy, W * zoom, { wide: true, shade: false, flip }); x.restore(); };
	const shade = (top, bottom) => { for (const [y0, y1, c] of [[0, 460, top], [H, 640, bottom]]) { const g = x.createLinearGradient(0, y0, 0, y1); g.addColorStop(0, c); g.addColorStop(1, c.slice(0, 7) + '00'); x.fillStyle = g; x.fillRect(0, Math.min(y0, y1), W, Math.abs(y1 - y0)); } };
	const rays = (X, Y, n, col, R = 1500, a = 0.32) => { x.save(); x.globalCompositeOperation = 'lighter'; x.translate(X, Y); for (let i = 0; i < n; i++) { const q = i / n * Math.PI * 2 + 0.1, w = Math.PI / n * 0.5; const g = x.createRadialGradient(0, 0, 60, 0, 0, R); g.addColorStop(0, col + Math.round(a * 255).toString(16).padStart(2, '0')); g.addColorStop(1, col + '00'); x.fillStyle = g; x.beginPath(); x.moveTo(0, 0); x.lineTo(Math.cos(q - w) * R, Math.sin(q - w) * R); x.lineTo(Math.cos(q + w) * R, Math.sin(q + w) * R); x.fill(); } x.restore(); };
	const beam = (X, w, col) => { x.save(); x.globalCompositeOperation = 'lighter'; const g = x.createLinearGradient(X - w, 0, X + w, 0); g.addColorStop(0, col + '00'); g.addColorStop(0.32, col + '66'); g.addColorStop(0.5, '#ffffffbb'); g.addColorStop(0.68, col + '66'); g.addColorStop(1, col + '00'); x.fillStyle = g; x.fillRect(X - w, 0, w * 2, H); x.restore(); };
	const bits = (n, col, x0, x1, y0, y1) => { for (let i = 0; i < n; i++) twinkle(x0 + rnd() * (x1 - x0), y0 + rnd() * (y1 - y0), 9 + rnd() * 26, col, 0.5 + rnd() * 0.5); };
	const confetti = (n, x0, x1, y0, y1) => { const cols = ['#ff5f6d', '#ffd23c', '#5fe07a', '#4aa8ff', '#b06bff', '#ffffff']; for (let i = 0; i < n; i++) { x.save(); x.translate(x0 + rnd() * (x1 - x0), y0 + rnd() * (y1 - y0)); x.rotate(rnd() * 6); x.fillStyle = cols[i % 6]; x.globalAlpha = 0.9; const s = 8 + rnd() * 12; x.fillRect(-s / 2, -s / 4, s, s / 2); x.restore(); } };
	const stand = async (n, X, foot, h, o = {}) => { ground(X, foot - h * 0.03, h * 1.05, h * 0.2, 0.5); await pic(n, X, foot - h / 2, h, o); };
	// starts at `left` and shrinks until it is no wider than `most`
	const title = (t, left, Y, px, cols, most = 720, rot = -4) => { x.font = `400 ${px}px Fredoka`; const wide = x.measureText(t).width + px * 0.3; if (wide > most) px *= most / wide; x.font = `400 ${px}px Fredoka`; word(t, left + px * 0.15 + x.measureText(t).width / 2, Y, px, cols[0], cols[1], { rot, fit: false, edge: 0.17, white: 0.045 }); };
	return {
		roll: async () => {
			await view('meadow'); shade('#1a4cc044', '#0a3a1a66'); rays(1330, 470, 18, '#fff4b0', 1500, 0.34); beam(1330, 330, '#7dffa8'); glow(1330, 480, 620, '#d8ff9a', 0.8);
			await stand('worldroot', 1330, 1010, 900, { halo: '#e8ffb0' });
			await stand('monarch', 930, 640, 400, { rot: -8, halo: '#ffffff' }); await stand('stag', 1735, 1040, 500, {}); await stand('bee', 1735, 470, 270, { rot: 8 }); await stand('sprout', 860, 1060, 440, {});
			bits(26, '#fffbd0', 720, 1880, 40, 760); title('ROLL', 60, 270, 330, GOLD, 680); title('for pets!', 80, 505, 170, WHITE, 600);
			band('1 in 200,000', 1330, 975, 84, '#ff5f9c', '#c81a5a', { rot: -2 }); await pic('star', 330, 830, 400, { rot: -14, halo: '#fff6c0' });
		},
		islands: async () => {
			await view('harbour'); shade('#1a5ae055', '#0a3a4a44'); glow(1500, 160, 520, '#fff2c0', 0.7);
			await stand('toucan', 1500, 640, 470, { rot: -6 }); await stand('husky', 1130, 1040, 560, {}); await stand('sprout', 660, 1060, 400, {}); await stand('penguin', 1620, 1065, 420, { flip: true });
			bits(14, '#ffffff', 900, 1850, 40, 500); title('36 ISLANDS', 60, 220, 250, GOLD, 1140); band('sail from the meadow to the stars', 640, 420, 58, '#2a9cff', '#0c4ab8', { rot: -4 });
		},
		collect: async () => {
			await view('candy'); shade('#a040d044', '#a01a6a44'); rays(1240, 420, 16, '#fff0fa', 1500, 0.3); glow(1240, 440, 620, '#ffffff', 0.7);
			await stand('palace', 1240, 900, 860, { halo: '#ffffff' }); await stand('cake', 1700, 900, 560, {}); await stand('alpaca', 830, 930, 470, { flip: true }); await stand('donut', 1560, 1065, 380, {}); await stand('gummy', 1010, 1065, 400, {}); await stand('kitty', 1290, 1070, 390, {});
			confetti(70, 60, 1880, 20, 640); bits(12, '#ffffff', 760, 1880, 40, 500); title('288', 50, 300, 360, PINK, 640); title('PETS', 70, 565, 240, GOLD, 600); band('collect them all', 370, 765, 72, '#8a5cff', '#4a1ac8', { rot: -4 });
		},
		lucky: async () => {
			await view('blossom', { zoom: 1.04 }); x.fillStyle = 'rgba(40,8,80,.38)'; x.fillRect(0, 0, W, H); shade('#2a0a6066', '#2a0a5088'); rays(1300, 500, 22, '#ffc0f0', 1700, 0.5); beam(1300, 460, '#ff8ae0'); glow(1300, 500, 760, '#ffd0f4', 1);
			await stand('sakura', 1300, 1000, 940, { halo: '#ffffff' }); bits(44, '#ffe8fa', 640, 1880, 20, 1000);
			title('How', 70, 200, 200, WHITE); title('LUCKY', 60, 420, 290, GOLD, 790); title('are you?', 80, 650, 190, WHITE); band('1 in 941,252,901', 1300, 960, 88, '#ffb52e', '#e0561a', { rot: -2 });
		},
		worlds: async () => {
			await view('moon'); shade('#1a0a6055', '#0a0a5066'); glow(1220, 420, 700, '#8a9cff', 0.8);
			await stand('selene', 1220, 960, 880, { halo: '#e8ecff' }); await pic('whale', 1640, 330, 480, { rot: -8, halo: '#7db8ff' }); await stand('astro', 860, 1050, 470, {}); await stand('eclipse', 1680, 1040, 470, { halo: '#ffb52e' }); await stand('moonmouse', 1450, 1065, 300, {});
			bits(34, '#ffffff', 60, 1880, 20, 560); title('3 WORLDS', 60, 240, 240, BLUE, 840); band('to the moon and beyond', 470, 440, 58, '#8a5cff', '#4a1ac8', { rot: -4 });
		},
		play: async () => {
			await view('bay'); shade('#1a5ae055', '#7a4a1a55'); rays(1380, 420, 16, '#fff4c0', 1500, 0.26); glow(1380, 440, 560, '#fff0c0', 0.6);
			await stand('sharkcap', 1380, 960, 780, { halo: '#ffffff' }); await stand('parrot', 1735, 640, 380, { rot: 6 }); await stand('chest', 1700, 1050, 360, {}); await stand('kraken', 1000, 1055, 470, {});
			bits(18, '#ffffff', 800, 1880, 40, 600); title('Fish!', 70, 190, 230, BLUE, 640); title('Race!', 130, 440, 230, GOLD, 640); title('Raid!', 70, 690, 230, PINK, 640);
			await pic('fish', 800, 160, 210, { wide: true, rot: -10, halo: '#ffffff' }); await pic('swirl', 765, 640, 190, { halo: '#ffffff' }); await pic('rocketboard', 330, 920, 400, { wide: true, rot: -6, halo: '#ffffff' });
		},
	};
};
