// One picture per badge in src/shared/Badges.luau (same key): a darker, engraved look with a laurel, so nobody takes them for something to buy.
import { S, M } from './brush.js';
export default ({ back, glow, twinkle, dust, pic, ground, word, band, halo, spark, rainbow, rim, slash, speed, moon, rnd, x, GOLD, GREEN, BLUE, PINK, WHITE, FIRE, LILAC }) => {
	const leaf = (X, Y, a, l, w, c) => { x.save(); x.translate(X, Y); x.rotate(a); x.beginPath(); x.moveTo(0, 0); x.quadraticCurveTo(l * 0.5, -w, l, 0); x.quadraticCurveTo(l * 0.5, w, 0, 0); x.strokeStyle = '#22123f'; x.lineWidth = 16; x.lineJoin = 'round'; x.stroke(); const g = x.createLinearGradient(0, -w, 0, w); g.addColorStop(0, c[0]); g.addColorStop(1, c[1]); x.fillStyle = g; x.fill(); x.restore(); };
	const laurel = (c) => { for (const pass of [0, 1]) for (const s of [-1, 1]) for (let i = 0; i < 9; i++) { const t = Math.PI / 2 + s * (0.34 + i * 0.235), R = 392; const X = M + Math.cos(t) * R, Y = M + Math.sin(t) * R, way = t + s * Math.PI / 2; if (pass === 0) leaf(X, Y, way + s * 0.55, 104 - i * 3, 25, c); else leaf(X, Y, way - s * 0.5, 104 - i * 3, 25, c); } };
	const gold = ['#ffe98a', '#e8950f'], silver = ['#f4f8ff', '#8fa2cc'], bronze = ['#ffcf9a', '#b8602a'], neon = ['#d8fffb', '#2ad0c8'];
	const badge = (mid, edge, ray, light, leaves, a, b, art) => async () => { back(mid, edge, ray, { rays: 10, at: [M, M] }); glow(M, 480, 400, light, 0.7); dust(10, '#ffffff', 330, 180); laurel(leaves); await art(); rim(a, b); };
	return {
		welcome: badge('#8fe6ff', '#1c3f9c', '#d0f4ff', '#e0fbff', bronze, '#ffdcb0', '#c8703a', async () => { ground(M, 735, 480); await pic('founder', M, 490, 560, { halo: '#ffffff' }); }),
		coral: badge('#7ff0e0', '#0c5a7a', '#d0fff4', '#e0fff8', bronze, '#ffdcb0', '#c8703a', async () => { await pic('island', M, 490, 590, { wide: true, halo: '#ffffff' }); }),
		legendary: badge('#ffd86a', '#8c3a0a', '#fff4c0', '#fff0a0', gold, '#fff2a8', '#ffa51e', async () => { await pic('egg', M, 505, 540, { halo: '#fff3a0' }); await pic('star', 650, 330, 230, { rot: 14, halo: '#fff3a0' }); }),
		giant: badge('#ff9a7a', '#6a1030', '#ffd8c0', '#ffd0a0', silver, '#f4f8ff', '#8fa2cc', async () => { await pic('sword', 452, 450, 410, { rot: -4, flip: true }); await pic('sword', 572, 450, 410, { rot: 4 }); await pic('crown', M, 560, 330, { wide: true, halo: '#ffe0a0' }); }),
		rebirth: badge('#d0a8ff', '#3a1290', '#f0e0ff', '#ffd0ff', gold, '#fff2a8', '#ffa51e', async () => { await pic('rebirth', M, 505, 560, { halo: '#ffffff' }); }),
		dream: badge('#ffc8ec', '#7a1f8c', '#fff0fa', '#fff0fa', silver, '#f4f8ff', '#8fa2cc', async () => { ground(M, 740, 480); await pic('kitsune', M, 490, 600, { wide: true, halo: '#ffffff' }); }),
		secret: badge('#6af0d0', '#0a2a3c', '#c0fff0', '#80ffe8', gold, '#fff2a8', '#ffa51e', async () => { glow(M, 480, 330, '#50ffd8', 1); await pic('unicorn', M, 490, 580, { dark: 1, halo: '#50ffd8' }); word('?', M, 480, 330, '#d8fff6', '#2ad8b8', { rot: 0 }); }),
		raid: badge('#c890ff', '#24084e', '#e8c8ff', '#e0a0ff', silver, '#f4f8ff', '#8fa2cc', async () => { await pic('swirl', M, 505, 590, { halo: '#e0a0ff' }); }),
		race: badge('#ffe08a', '#1c6a8c', '#fff8d0', '#ffffff', bronze, '#ffdcb0', '#c8703a', async () => { await pic('flag', 640, 440, 400, { rot: 10 }); await pic('rocketboard', M, 545, 620, { wide: true, halo: '#ffffff' }); }),
		angler: badge('#8ad8ff', '#0c3a8c', '#d8f4ff', '#d0f4ff', silver, '#f4f8ff', '#8fa2cc', async () => { await pic('fish', M, 500, 610, { wide: true, rot: -10, halo: '#ffffff' }); }),
		beyond: badge('#a8b0ff', '#0c0a3c', '#d8dcff', '#c8d0ff', gold, '#fff2a8', '#ffa51e', async () => { for (let i = 0; i < 20; i++) twinkle(230 + rnd() * 560, 210 + rnd() * 380, 6 + rnd() * 12, '#ffffff', 0.8); moon(655, 350, 110); ground(M, 745, 420); await pic('rabbit', 470, 500, 540, { halo: '#ffffff' }); }),
		genesis: badge('#ffffff', '#6a1ab8', '#ffe8ff', '#ffffff', neon, '#d8fffb', '#2ad0c8', async () => { glow(M, 480, 380, '#fff0a0', 1); ground(M, 745, 520); await pic('lion', M, 465, 600, { halo: '#fff6c0' }); }),
		collector: badge('#9af0a0', '#0c5a3c', '#e0ffd8', '#e8ffd8', gold, '#fff2a8', '#ffa51e', async () => { await pic('book', M, 500, 560, { rot: -4, halo: '#ffffff' }); }),
		huge: badge('#ffb87a', '#8c1f3a', '#ffe8c8', '#ffe0b0', gold, '#fff2a8', '#ffa51e', async () => { ground(M, 765, 620); await pic('burger', 550, 480, 640, { wide: true, halo: '#ffffff' }); await pic('duck', 285, 660, 210, {}); }),
		stars: badge('#7a86ff', '#140a5a', '#c0c8ff', '#fff0a0', neon, '#d8fffb', '#2ad0c8', async () => { await pic('bits', M, 500, 600, { halo: '#fff0a0' }); }),
	};
};
