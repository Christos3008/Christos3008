// The painted pieces that windows, buttons and cards are made of, at twice the size they are shown.
// Grey pieces are tinted by the game with the colour of their subject; white see-through ones lie on top as shine.
const g = (v, a = 1) => `rgba(${Math.round(v * 255)},${Math.round(v * 255)},${Math.round(v * 255)},${a})`;
const white = (a) => `rgba(255,255,255,${a})`, ink = (a) => `rgba(26,12,56,${a})`;
// rounded box whose corners flow into the sides instead of starting abruptly
const rr = (c, x, y, w, h, r) => { r = Math.min(r, w / 2, h / 2); const k = r * 1.18 > Math.min(w, h) / 2 ? r : r * 1.18, q = k * 0.36; c.beginPath(); c.moveTo(x + k, y); c.lineTo(x + w - k, y); c.bezierCurveTo(x + w - q, y, x + w, y + q, x + w, y + k); c.lineTo(x + w, y + h - k); c.bezierCurveTo(x + w, y + h - q, x + w - q, y + h, x + w - k, y + h); c.lineTo(x + k, y + h); c.bezierCurveTo(x + q, y + h, x, y + h - q, x, y + h - k); c.lineTo(x, y + k); c.bezierCurveTo(x, y + q, x + q, y, x + k, y); c.closePath(); };
const ramp = (c, y0, y1, ...stops) => { const l = c.createLinearGradient(0, y0, 0, y1); stops.forEach(([t, s]) => l.addColorStop(t, s)); return l; };
const box = (c, x, y, w, h, r, fill) => { rr(c, x, y, w, h, r); c.fillStyle = fill; c.fill(); };
const clip = (c, x, y, w, h, r, fn) => { c.save(); rr(c, x, y, w, h, r); c.clip(); fn(); c.restore(); };
// shadow that falls inwards from the edge of a hole
const inset = (c, x, y, w, h, r, color, blur, dy) => clip(c, x, y, w, h, r, () => { c.shadowColor = color; c.shadowBlur = blur; c.shadowOffsetY = dy; c.fillStyle = '#000'; c.beginPath(); c.rect(x - 200, y - 200, w + 400, h + 400); const k = Math.min(r, w / 2, h / 2); c.roundRect(x, y, w, h, k); c.fill('evenodd'); });
const line = (c, x, y, w, h, r, color, t) => { rr(c, x + t / 2, y + t / 2, w - t, h - t, r - t / 2); c.strokeStyle = color; c.lineWidth = t; c.stroke(); };
const starPath = (c, x, y, R, r, n = 5, turn = -Math.PI / 2) => { c.beginPath(); for (let i = 0; i < n * 2; i++) { const a = turn + i * Math.PI / n, q = i % 2 ? r : R; c.lineTo(x + Math.cos(a) * q, y + Math.sin(a) * q); } c.closePath(); };
const spark = (c, x, y, s, a = 1) => { c.save(); c.translate(x, y); const q = c.createRadialGradient(0, 0, 0, 0, 0, s); q.addColorStop(0, white(a)); q.addColorStop(0.35, white(a * 0.3)); q.addColorStop(1, white(0)); c.fillStyle = q; c.beginPath(); c.arc(0, 0, s, 0, 7); c.fill(); c.fillStyle = white(a); c.beginPath(); for (let i = 0; i < 4; i++) { const t = i * Math.PI / 2; c.lineTo(Math.cos(t) * s, Math.sin(t) * s); c.quadraticCurveTo(0, 0, Math.cos(t + Math.PI / 2) * s, Math.sin(t + Math.PI / 2) * s); } c.fill(); c.restore(); };
const paw = (c, x, y, s, turn, fill) => { c.save(); c.translate(x, y); c.rotate(turn); c.scale(s, s); c.fillStyle = fill; c.beginPath(); c.ellipse(0, 6, 11, 9, 0, 0, 7); c.fill(); for (const [a, b, r] of [[-12, -4, 4.4], [-4.6, -10, 4.8], [4.6, -10, 4.8], [12, -4, 4.4]]) { c.beginPath(); c.ellipse(a, b, r, r * 1.3, a * 0.03, 0, 7); c.fill(); } c.restore(); };
const clover = (c, x, y, s, turn, fill) => { c.save(); c.translate(x, y); c.rotate(turn); c.scale(s, s); c.fillStyle = fill; for (let i = 0; i < 4; i++) { c.rotate(Math.PI / 2); c.beginPath(); c.moveTo(0, 0); c.bezierCurveTo(-14, -8, -10, -20, 0, -14); c.bezierCurveTo(10, -20, 14, -8, 0, 0); c.fill(); } c.fillRect(-1.5, 0, 3, 18); c.restore(); };
const fan = (c, x, y, R, n, color, a) => { for (let i = 0; i < n; i++) { const t = i / n * Math.PI * 2; const q = c.createRadialGradient(x, y, 0, x, y, R); q.addColorStop(0, color(a)); q.addColorStop(1, color(0)); c.fillStyle = q; c.beginPath(); c.moveTo(x, y); c.arc(x, y, R, t, t + Math.PI / n); c.fill(); } };

export const FRAMES = {};
const add = (name, w, h, slice, draw, o = {}) => { FRAMES[name] = { w, h, slice, draw, ...o }; };

// buttons ---------------------------------------------------------------------------
add('btn', 128, 128, [58, 58, 70, 70], (c) => {
	c.shadowColor = ink(0.35); c.shadowBlur = 7; c.shadowOffsetY = 4; box(c, 5, 3, 118, 117, 43, g(0.2)); c.shadowColor = 'transparent';
	box(c, 12, 10, 104, 103, 36, g(0.58));
	box(c, 12, 10, 104, 89, 36, ramp(c, 10, 99, [0, g(1)], [0.5, g(0.97)], [1, g(0.86)]));
});
add('btn_shine', 128, 128, [58, 58, 70, 70], (c) => {
	clip(c, 12, 10, 104, 89, 36, () => { c.fillStyle = ramp(c, 10, 54, [0, white(0.5)], [1, white(0.1)]); c.beginPath(); c.moveTo(0, 0); c.lineTo(128, 0); c.lineTo(128, 52); c.quadraticCurveTo(64, 58, 0, 52); c.fill(); c.fillStyle = ramp(c, 76, 99, [0, white(0)], [1, white(0.2)]); c.fillRect(0, 76, 128, 24); });
	c.save(); c.beginPath(); c.rect(0, 0, 128, 42); c.clip(); line(c, 14, 12, 100, 88, 34, ramp(c, 12, 44, [0, white(0.95)], [1, white(0)]), 4); c.restore();
	c.fillStyle = white(0.9); c.beginPath(); c.ellipse(33, 28, 9, 4.6, -0.6, 0, 7); c.fill(); c.beginPath(); c.arc(22.5, 39, 3, 0, 7); c.fill();
});
add('btn_flat', 128, 128, [58, 58, 70, 70], (c) => { // pressed or switched off
	box(c, 5, 5, 118, 115, 43, g(0.2)); box(c, 12, 12, 104, 101, 36, ramp(c, 12, 113, [0, g(0.8)], [0.25, g(0.92)], [1, g(1)]));
});
// the hero button: a gold bar in a cream frame
add('hero', 288, 208, [104, 102, 184, 106], (c) => {
	c.shadowColor = ink(0.45); c.shadowBlur = 12; c.shadowOffsetY = 8; box(c, 9, 6, 270, 188, 66, '#3a1240'); c.shadowColor = 'transparent';
	box(c, 18, 15, 252, 170, 58, ramp(c, 15, 185, [0, '#fffdf0'], [0.5, '#ffe9a8'], [1, '#f0a42c']));
	box(c, 31, 28, 226, 144, 46, '#8a3a06');
	box(c, 36, 33, 216, 134, 42, '#d96a00');
	box(c, 36, 33, 216, 118, 42, ramp(c, 33, 151, [0, '#ffe45c'], [0.5, '#ffc21a'], [1, '#ff9a0a']));
	clip(c, 36, 33, 216, 118, 42, () => { c.fillStyle = ramp(c, 33, 90, [0, white(0.75)], [1, white(0.08)]); c.beginPath(); c.moveTo(0, 0); c.lineTo(288, 0); c.lineTo(288, 86); c.quadraticCurveTo(144, 100, 0, 86); c.fill(); });
	c.fillStyle = white(0.95); c.beginPath(); c.ellipse(62, 54, 15, 7.5, -0.6, 0, 7); c.fill(); c.beginPath(); c.arc(45, 72, 5, 0, 7); c.fill();
});
// square tiles of the menu around the screen
add('tile', 176, 176, [80, 80, 96, 96], (c) => {
	c.shadowColor = ink(0.4); c.shadowBlur = 9; c.shadowOffsetY = 5; box(c, 7, 4, 162, 160, 56, g(0.18)); c.shadowColor = 'transparent';
	box(c, 15, 12, 146, 144, 48, g(0.55)); box(c, 15, 12, 146, 130, 48, ramp(c, 12, 142, [0, g(1)], [0.55, g(0.93)], [1, g(0.76)]));
	inset(c, 15, 12, 146, 130, 48, g(0.35, 0.55), 16, -5);
});
add('tile_shine', 176, 176, [80, 80, 96, 96], (c) => {
	line(c, 19, 16, 138, 122, 44, ramp(c, 16, 138, [0, white(0.95)], [0.4, white(0.35)], [1, white(0.12)]), 5);
	clip(c, 24, 21, 128, 112, 40, () => { c.fillStyle = ramp(c, 21, 82, [0, white(0.42)], [1, white(0.06)]); c.beginPath(); c.moveTo(0, 0); c.lineTo(176, 0); c.lineTo(176, 66); c.quadraticCurveTo(88, 96, 0, 66); c.fill(); });
	c.fillStyle = white(0.92); c.beginPath(); c.ellipse(42, 34, 10, 5, -0.65, 0, 7); c.fill();
});
// windows ---------------------------------------------------------------------------
add('win', 208, 280, [78, 140, 130, 200], (c) => { // the moulded frame with its wide header
	c.shadowColor = ink(0.55); c.shadowBlur = 14; c.shadowOffsetY = 6; box(c, 8, 6, 192, 260, 66, g(0.16)); c.shadowColor = 'transparent';
	box(c, 18, 16, 172, 240, 57, ramp(c, 16, 256, [0, g(1)], [0.2, g(0.99)], [0.48, g(0.91)], [0.5, g(0.95)], [1, g(0.86)]));
	clip(c, 18, 16, 172, 240, 57, () => { c.fillStyle = g(0.62); c.fillRect(0, 246, 208, 12); });
});
add('win_shine', 208, 280, [78, 140, 130, 200], (c) => {
	line(c, 21, 19, 166, 234, 54, ramp(c, 19, 253, [0, white(0.95)], [0.12, white(0.4)], [0.5, white(0.28)], [1, white(0.14)]), 5);
	clip(c, 26, 24, 156, 224, 50, () => { c.fillStyle = ramp(c, 24, 78, [0, white(0.34)], [1, white(0.04)]); c.fillRect(0, 0, 208, 76); });
});
add('paper', 144, 144, [64, 64, 80, 80], (c) => { // the sheet inside the frame
	box(c, 2, 2, 140, 140, 46, g(0.42)); box(c, 7, 7, 130, 130, 41, ramp(c, 7, 137, [0, g(0.965)], [1, g(1)]));
	inset(c, 7, 7, 130, 130, 41, g(0.3, 0.5), 18, 7);
});
add('card', 112, 116, [50, 50, 62, 62], (c) => { // white card, lies on the sheet
	c.shadowColor = ink(0.28); c.shadowBlur = 8; c.shadowOffsetY = 4; box(c, 6, 4, 100, 102, 34, g(0.7)); c.shadowColor = 'transparent';
	box(c, 6, 4, 100, 102, 34, g(0.72)); box(c, 10, 8, 92, 88, 30, ramp(c, 8, 96, [0, g(1)], [1, g(0.955)]));
});
add('well', 112, 112, [50, 50, 62, 62], (c) => { // a dip in the sheet
	box(c, 4, 4, 104, 104, 34, g(0.74)); box(c, 8, 8, 96, 96, 30, ramp(c, 8, 104, [0, g(0.92)], [1, g(0.98)])); inset(c, 8, 8, 96, 96, 30, g(0.35, 0.6), 12, 6);
	c.fillStyle = 'rgba(0,0,0,0)';
});
add('block', 136, 140, [60, 60, 76, 76], (c) => { // coloured card
	c.shadowColor = ink(0.32); c.shadowBlur = 8; c.shadowOffsetY = 4; box(c, 6, 4, 124, 126, 44, g(0.24)); c.shadowColor = 'transparent';
	box(c, 13, 11, 110, 112, 37, g(0.68)); box(c, 13, 11, 110, 102, 37, ramp(c, 11, 113, [0, g(1)], [0.6, g(0.98)], [1, g(0.9)]));
});
add('block_shine', 136, 140, [60, 60, 76, 76], (c) => {
	line(c, 16, 14, 104, 96, 34, ramp(c, 14, 110, [0, white(0.85)], [0.3, white(0.3)], [1, white(0.1)]), 4);
	clip(c, 20, 18, 96, 88, 30, () => { c.fillStyle = ramp(c, 18, 58, [0, white(0.22)], [1, white(0)]); c.fillRect(0, 0, 136, 60); });
});
add('ring', 136, 140, [60, 60, 76, 76], (c) => line(c, 4, 2, 128, 130, 46, white(1), 10)); // chosen
// small parts -----------------------------------------------------------------------
add('pill', 96, 96, [46, 46, 50, 50], (c) => { c.shadowColor = ink(0.4); c.shadowBlur = 6; c.shadowOffsetY = 3; box(c, 5, 3, 86, 86, 43, 'rgba(20,9,46,.95)'); c.shadowColor = 'transparent'; c.globalCompositeOperation = 'destination-out'; box(c, 10, 8, 76, 76, 38, '#000'); c.globalCompositeOperation = 'source-over'; box(c, 10, 8, 76, 76, 38, ramp(c, 8, 84, [0, 'rgba(30,16,66,.86)'], [1, 'rgba(58,40,112,.8)'])); inset(c, 10, 8, 76, 76, 38, 'rgba(6,2,24,.8)', 9, 5); c.save(); c.beginPath(); c.rect(0, 60, 96, 36); c.clip(); line(c, 11, 9, 74, 74, 37, ramp(c, 60, 84, [0, white(0)], [1, white(0.4)]), 3); c.restore(); });
add('pill_rim', 96, 96, [46, 46, 50, 50], (c) => line(c, 9, 7, 78, 78, 39, white(1), 5));
add('tube', 96, 96, [46, 46, 50, 50], (c) => { box(c, 3, 3, 90, 90, 45, '#1c0e3c'); box(c, 11, 11, 74, 74, 37, ramp(c, 11, 85, [0, '#2a1b56'], [1, '#4a3a86'])); inset(c, 11, 11, 74, 74, 37, 'rgba(8,2,28,.9)', 12, 7); });
add('fill', 80, 80, [38, 38, 42, 42], (c) => { box(c, 0, 0, 80, 80, 40, g(0.62)); box(c, 0, 0, 80, 70, 38, ramp(c, 0, 70, [0, g(1)], [1, g(0.86)])); });
add('fill_shine', 80, 80, [38, 38, 42, 42], (c) => { box(c, 14, 9, 52, 20, 10, ramp(c, 9, 29, [0, white(0.8)], [1, white(0.25)])); });
const track = (c, on) => { box(c, 3, 3, 162, 74, 37, on ? '#0c4a26' : '#2c2550'); box(c, 10, 10, 148, 60, 30, on ? ramp(c, 10, 70, [0, '#1fb250'], [1, '#54e06a']) : ramp(c, 10, 70, [0, '#6b6496'], [1, '#918bbb'])); inset(c, 10, 10, 148, 60, 30, on ? 'rgba(4,60,24,.8)' : 'rgba(24,16,60,.7)', 10, 6); };
const knob = (c, x) => { c.shadowColor = ink(0.5); c.shadowBlur = 6; c.shadowOffsetY = 4; box(c, x, 5, 70, 70, 35, '#2a1c50'); c.shadowColor = 'transparent'; box(c, x + 6, 11, 58, 58, 29, ramp(c, 11, 69, [0, '#ffffff'], [1, '#cfc8ee'])); box(c, x + 14, 15, 42, 18, 9, white(0.9)); };
add('switch_on', 168, 82, null, (c) => { track(c, true); c.strokeStyle = '#fff'; c.lineWidth = 9; c.lineCap = c.lineJoin = 'round'; c.beginPath(); c.moveTo(34, 40); c.lineTo(46, 52); c.lineTo(68, 28); c.stroke(); knob(c, 93); });
add('switch_off', 168, 82, null, (c) => { track(c, false); c.strokeStyle = white(0.75); c.lineWidth = 9; c.lineCap = 'round'; c.beginPath(); c.moveTo(106, 28); c.lineTo(130, 52); c.moveTo(130, 28); c.lineTo(106, 52); c.stroke(); knob(c, 5); });
add('dot', 64, 64, null, (c) => { c.shadowColor = ink(0.45); c.shadowBlur = 5; c.shadowOffsetY = 3; box(c, 4, 2, 56, 56, 28, '#5a0c26'); c.shadowColor = 'transparent'; box(c, 9, 7, 46, 46, 23, ramp(c, 7, 53, [0, '#ff7a86'], [0.5, '#ff2f4f'], [1, '#d8103a'])); box(c, 16, 10, 32, 15, 8, white(0.45)); c.fillStyle = '#fff'; c.beginPath(); c.roundRect(27.5, 15, 9, 20, 4.5); c.fill(); c.beginPath(); c.arc(32, 42.5, 5, 0, 7); c.fill(); });
add('medallion', 96, 96, null, (c) => { box(c, 2, 2, 92, 92, 46, g(0.2)); box(c, 9, 9, 78, 78, 39, ramp(c, 9, 87, [0, g(1)], [1, g(0.7)])); box(c, 16, 16, 64, 64, 32, ramp(c, 16, 80, [0, g(0.66)], [1, g(0.9)])); });
add('ribbon', 340, 128, [110, 60, 230, 64], (c) => { // banner with folded ends
	for (const s of [0, 1]) { c.save(); if (s) { c.translate(340, 0); c.scale(-1, 1); } c.fillStyle = g(0.16); c.beginPath(); c.moveTo(2, 34); c.lineTo(92, 34); c.lineTo(92, 124); c.lineTo(2, 124); c.lineTo(30, 79); c.closePath(); c.lineJoin = 'round'; c.lineWidth = 6; c.strokeStyle = g(0.16); c.fill(); c.stroke(); c.fillStyle = ramp(c, 34, 124, [0, g(0.62)], [1, g(0.74)]); c.beginPath(); c.moveTo(10, 40); c.lineTo(86, 40); c.lineTo(86, 118); c.lineTo(11, 118); c.lineTo(36, 79); c.closePath(); c.fill(); c.fillStyle = g(0.3); c.beginPath(); c.moveTo(58, 106); c.lineTo(88, 106); c.lineTo(88, 124); c.closePath(); c.fill(); c.restore(); }
	c.shadowColor = ink(0.4); c.shadowBlur = 8; c.shadowOffsetY = 5; box(c, 54, 4, 232, 100, 26, g(0.16)); c.shadowColor = 'transparent'; box(c, 61, 11, 218, 86, 20, g(0.6)); box(c, 61, 11, 218, 78, 20, ramp(c, 11, 89, [0, g(1)], [1, g(0.86)]));
	line(c, 65, 15, 210, 70, 17, 'rgba(255,255,255,.55)', 3);
});
add('shadow', 128, 128, [60, 60, 68, 68], (c) => { c.shadowColor = 'rgba(14,4,40,.75)'; c.shadowBlur = 26; c.shadowOffsetX = 400; c.fillStyle = '#000'; rr(c, -372, 28, 72, 72, 24); c.fill(); });
add('glow', 256, 256, null, (c) => { const q = c.createRadialGradient(128, 128, 0, 128, 128, 128); [[0, 1], [0.25, 0.72], [0.5, 0.34], [0.75, 0.1], [1, 0]].forEach(([t, a]) => q.addColorStop(t, white(a))); c.fillStyle = q; c.fillRect(0, 0, 256, 256); });
add('rays', 512, 512, null, (c) => { fan(c, 256, 256, 256, 14, white, 0.95); c.globalCompositeOperation = 'source-over'; });
add('spark', 96, 96, null, (c) => spark(c, 48, 48, 46));
add('halo', 256, 256, null, (c) => { const q = c.createRadialGradient(128, 128, 0, 128, 128, 128); [[0, 0], [0.62, 0], [0.76, 0.35], [0.84, 1], [0.9, 0.5], [1, 0]].forEach(([t, a]) => q.addColorStop(t, white(a))); c.fillStyle = q; c.fillRect(0, 0, 256, 256); });
add('sheen', 256, 128, null, (c) => { const l = c.createLinearGradient(70, 0, 186, 30); [[0, 0], [0.3, 0.75], [0.52, 0.75], [0.56, 0.1], [0.68, 0.1], [0.72, 0.5], [0.84, 0.5], [0.9, 0]].forEach(([t, a]) => l.addColorStop(t, white(a))); c.fillStyle = l; c.fillRect(0, 0, 256, 128); });
// repeating patterns, each its own picture because pieces of a sheet can't repeat
add('pattern', 256, 256, null, (c) => { const w = white(1); const all = [[32, 34, 'p', -0.3], [96, 30, 's', 0.2], [160, 36, 'c', 0.3], [224, 30, 'd', -0.25], [0, 98, 's', -0.2], [64, 96, 'd', 0.3], [128, 98, 'p', 0.25], [192, 94, 's', -0.3], [32, 162, 'c', -0.3], [96, 158, 'p', 0.35], [160, 162, 'd', -0.2], [224, 160, 'p', -0.35], [0, 224, 'p', 0.3], [64, 226, 's', 0.25], [128, 224, 'c', -0.2], [192, 226, 's', 0.2]];
	for (const [x, y, t, a] of all) for (const dx of [0, 256]) { const X = x + dx; if (X > 280) continue; if (t === 'p') paw(c, X, y, 1.05, a, w); else if (t === 'c') clover(c, X, y, 0.95, a, w); else if (t === 's') { c.fillStyle = w; c.lineJoin = 'round'; c.strokeStyle = w; c.lineWidth = 4; starPath(c, X, y, 14, 7, 5, a - Math.PI / 2); c.fill(); c.stroke(); } else { c.save(); c.translate(X, y); c.rotate(a); c.fillStyle = w; c.beginPath(); c.roundRect(-13, -13, 26, 26, 6); c.fill(); c.globalCompositeOperation = 'destination-out'; for (const [u, v] of [[-6, -6], [6, 6], [0, 0], [6, -6], [-6, 6]]) { c.beginPath(); c.arc(u, v, 2.7, 0, 7); c.fill(); } c.restore(); } }
}, { alone: true });

// cards of the eight tiers: the rarer, the richer ------------------------------------
const TIERS = [
	['common', '#aeb9d6', '#6f7ca6', '#e9eefb', 0], ['uncommon', '#4fdc6a', '#17944a', '#d6ffd9', 0], ['rare', '#3aa6ff', '#1756d6', '#d3efff', 1], ['epic', '#b464ff', '#6a1fd6', '#f1d9ff', 1],
	['legendary', '#ffb51f', '#e06a00', '#fff2b8', 2], ['mythic', '#ff4a78', '#b80f4e', '#ffd6df', 2], ['secret', '#25e0c8', '#08788a', '#d2fff4', 3], ['divine', '#fff3c8', '#b98cff', '#ffffff', 4], ['exclusive', '#5ce6ff', '#ff4fc3', '#ffffff', 5],
];
const mix = (a, b, t) => { const p = (s) => [1, 3, 5].map((i) => parseInt(s.slice(i, i + 2), 16)); const x = p(a), y = p(b); return '#' + x.map((v, i) => Math.round(v + (y[i] - v) * t).toString(16).padStart(2, '0')).join(''); };
const RAINBOW = ['#ff5d7a', '#ffae3d', '#fff06a', '#62e87a', '#4cc8ff', '#a77bff', '#ff74d4', '#ff5d7a'];
for (const [name, top, bottom, light, rank] of TIERS) add('tier_' + name, 216, 240, [84, 84, 132, 140], (c) => {
	const dark = mix(bottom, '#140830', 0.62);
	c.shadowColor = ink(0.4); c.shadowBlur = 9; c.shadowOffsetY = 5; box(c, 7, 5, 202, 222, 46, dark); c.shadowColor = 'transparent';
	// frame
	let rim = ramp(c, 13, 219, [0, light], [0.35, top], [0.7, bottom], [1, mix(bottom, top, 0.6)]);
	if (rank === 2) rim = ramp(c, 13, 219, [0, '#fffbe0'], [0.18, '#ffd64a'], [0.45, '#e08a08'], [0.55, '#ffe27a'], [0.8, '#d07600'], [1, '#ffcf4a']);
	if (rank === 3) rim = ramp(c, 13, 219, [0, '#ffffff'], [0.2, '#8dfff0'], [0.45, '#0f9aa6'], [0.55, '#c8fff8'], [0.8, '#0b7f92'], [1, '#6af5e2']);
	if (rank === 4) { rim = c.createLinearGradient(10, 10, 206, 226); RAINBOW.forEach((q, i) => rim.addColorStop(i / 7, q)); }
	box(c, 14, 12, 188, 208, 40, rim);
	line(c, 16, 14, 184, 204, 38, ramp(c, 14, 218, [0, white(0.9)], [0.3, white(0.25)], [1, white(0.35)]), 4);
	if (rank === 5) { rim = c.createLinearGradient(10, 10, 206, 226); [[0, '#ffffff'], [0.18, '#54e8ff'], [0.4, '#2b7bff'], [0.5, '#d9f7ff'], [0.62, '#ff5fd0'], [0.85, '#a02bff'], [1, '#ffd0f4']].forEach(([a, b]) => rim.addColorStop(a, b)); }
	const t = rank >= 2 ? 15 : 12;
	box(c, 14 + t - 4, 12 + t - 4, 188 - 2 * t + 8, 208 - 2 * t + 8, 32, dark);
	const x = 14 + t, y = 12 + t, w = 188 - 2 * t, h = 208 - 2 * t;
	const field = rank === 5 ? ramp(c, y, y + h, [0, '#2a2bb8'], [0.55, '#4a9bff'], [1, '#ff9fe0']) : rank === 4 ? ramp(c, y, y + h, [0, '#6b3fd6'], [0.5, '#c06bff'], [1, '#ffb3e6']) : ramp(c, y, y + h, [0, mix(bottom, '#1a0a3c', 0.18)], [0.55, top], [1, mix(top, light, 0.55)]);
	box(c, x, y, w, h, 28, field);
	clip(c, x, y, w, h, 28, () => { const q = c.createRadialGradient(108, 100, 6, 108, 100, 104); q.addColorStop(0, white(0.72)); q.addColorStop(0.45, white(0.26)); q.addColorStop(1, white(0)); c.fillStyle = q; c.fillRect(0, 0, 216, 240); c.fillStyle = ramp(c, y, y + 46, [0, white(0.28)], [1, white(0)]); c.fillRect(0, 0, 216, y + 46); });
	inset(c, x, y, w, h, 28, 'rgba(20,6,50,.55)', 12, 5);
	// studs and jewels on the frame
	if (rank === 1) for (const [a, b] of [[29, 27], [187, 27], [29, 205], [187, 205]]) { c.fillStyle = dark; c.beginPath(); c.arc(a, b, 8, 0, 7); c.fill(); c.fillStyle = light; c.beginPath(); c.arc(a, b - 1, 5, 0, 7); c.fill(); }
	if (rank >= 2) for (const [a, b, sx, sy] of [[24, 22, 1, 1], [192, 22, -1, 1], [24, 210, 1, -1], [192, 210, -1, -1]]) {
		c.save(); c.translate(a, b); c.scale(sx, sy); // a corner clasp with a stone
		c.beginPath(); c.moveTo(-14, -14); c.quadraticCurveTo(24, -20, 48, -8); c.quadraticCurveTo(26, -2, 17, 8); c.quadraticCurveTo(-1, 25, -8, 46); c.quadraticCurveTo(-20, 22, -14, -14); c.closePath();
		c.lineWidth = 7; c.lineJoin = 'round'; c.strokeStyle = dark; c.stroke(); const l = c.createLinearGradient(-14, -14, 26, 30); if (rank === 4) { l.addColorStop(0, '#ffffff'); l.addColorStop(0.5, '#ffe9a8'); l.addColorStop(1, '#ffc23d'); } else if (rank === 5) { l.addColorStop(0, '#ffffff'); l.addColorStop(1, '#ff7ad8'); } else if (rank === 3) { l.addColorStop(0, '#f4fffd'); l.addColorStop(1, '#3fd8cc'); } else { l.addColorStop(0, '#fff6c4'); l.addColorStop(1, '#f09a10'); } c.fillStyle = l; c.fill();
		c.restore(); const s = rank === 5 ? '#22c8ff' : rank === 4 ? '#ff6ad5' : rank === 3 ? '#8a4bff' : name === 'mythic' ? '#ff2f5e' : '#ff7a1a'; const X = a + sx * 4, Y = b + sy * 5; c.fillStyle = dark; c.beginPath(); c.arc(X, Y, 11, 0, 7); c.fill(); const q = c.createRadialGradient(X - 3, Y - 3, 1, X, Y, 9); q.addColorStop(0, '#fff'); q.addColorStop(0.35, mix(s, '#ffffff', 0.35)); q.addColorStop(1, s); c.fillStyle = q; c.beginPath(); c.arc(X, Y, 8, 0, 7); c.fill();
	}
});
