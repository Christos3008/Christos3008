// node tools/art/draw.cjs <out folder> icons|frames [names...]
// Draws the pictures of the interface with a real browser. Needs playwright; three.js is looked for in $THREE.
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const [out, what, ...only] = process.argv.slice(2);
const THREE = process.env.THREE || path.join(process.cwd(), 'node_modules/three');
const SIZES = [[168, 4.4], [56, 2.1]]; // big ones, and small ones for badges and buttons
const TYPES = { '.js': 'text/javascript', '.html': 'text/html', '.woff2': 'font/woff2' };
const server = http.createServer((q, a) => {
	const url = decodeURIComponent(q.url.split('?')[0]);
	const file = url.startsWith('/three/') ? path.join(THREE, url.slice(7)) : path.join(__dirname, url);
	fs.readFile(file, (e, d) => { if (e) { a.statusCode = 404; return a.end(); } a.setHeader('content-type', TYPES[path.extname(file)] || 'text/plain'); a.end(d); });
}).listen(0, async () => {
	const base = `http://localhost:${server.address().port}/`;
	const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
	fs.mkdirSync(out, { recursive: true });
	const open = async (page) => { const p = await browser.newPage(); p.on('pageerror', (e) => console.log('ERROR', e.message)); p.on('console', (m) => m.type() === 'error' && console.log(m.text())); await p.goto(base + page); await p.waitForFunction('window.ready', null, { timeout: 30000 }); return p; };
	const first = await open(what === 'icons' ? 'stage.html' : 'frames.html');
	const names = (await first.evaluate('window.names')).filter((n) => !only.length || only.includes(n));
	const work = async (page) => { for (let n; (n = names.shift()); ) { const urls = await page.evaluate(([n, s]) => window.shoot(n, s), [n, SIZES]); urls.forEach((url, i) => fs.writeFileSync(path.join(out, n + (i ? '@small' : '') + '.png'), Buffer.from(url.split(',')[1], 'base64'))); } };
	if (what === 'frames') fs.writeFileSync(path.join(out, 'slices.json'), JSON.stringify(await first.evaluate('window.slices')));
	await Promise.all([work(first), ...(names.length > 6 ? [1, 2].map(async () => work(await open(what === 'icons' ? 'stage.html' : 'frames.html'))) : [])]);
	await browser.close(); server.close();
});
