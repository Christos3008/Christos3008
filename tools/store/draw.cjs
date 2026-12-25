// node tools/store/draw.cjs <folder with the cut-out models: pets/ and icons/> <out folder> passes|products|badges|icons|thumbs [names...]
// Paints the pictures for Roblox: 512 x 512, and 1920 x 1080 for thumbs. "gift:<name>" paints the version for a present.
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const [pics, out, kind, ...only] = process.argv.slice(2);
const TYPES = { '.js': 'text/javascript', '.html': 'text/html', '.woff2': 'font/woff2', '.png': 'image/png' };
const server = http.createServer((q, a) => {
	const url = decodeURIComponent(q.url.split('?')[0]);
	fs.readFile(url.startsWith('/pics/') ? path.join(pics, url.slice(6)) : path.join(__dirname, url), (e, d) => { if (e) { a.statusCode = 404; return a.end(); } a.setHeader('content-type', TYPES[path.extname(url)] || 'text/plain'); a.end(d); });
}).listen(0, async () => {
	const browser = await chromium.launch();
	fs.mkdirSync(out, { recursive: true });
	let failed = 0;
	const open = async () => { const p = await browser.newPage(); p.on('pageerror', (e) => console.log('ERROR', e.message)); await p.goto(`http://localhost:${server.address().port}/page.html`); await p.waitForFunction('window.ready', null, { timeout: 20000 }); return p; };
	const first = await open();
	const names = only.length ? [...only] : await first.evaluate((k) => window.names(k), kind);
	const work = async (page) => { for (let n; (n = names.shift()); ) { const gift = n.startsWith('gift:'), name = gift ? n.slice(5) : n; try { const url = await page.evaluate((a) => window.paint(...a), [kind, name, gift, kind === 'thumbs' ? 1920 : 512]); fs.writeFileSync(path.join(out, (gift ? 'gift_' : '') + name + '.png'), Buffer.from(url.split(',')[1], 'base64')); } catch (e) { failed++; console.log(n, e.message.split('\n')[0]); } } };
	await Promise.all([work(first), ...(names.length > 6 ? [1, 2].map(async () => work(await open())) : [])]);
	await browser.close(); server.close(); process.exitCode = failed ? 1 : 0;
});
