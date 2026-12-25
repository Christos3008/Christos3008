// Brushes for the pictures of the store, the badges and the game's page. Everything is painted on a 1024 x 1024 square
// and has to stay inside its circle, because Roblox trims these pictures to a circle.
export const S = 1024, M = S / 2, INK = '#22123f';
export const brushes = (x, load, seed0) => {
	let seed = seed0;
	const rnd = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };
	const rgba = (h, a) => { const v = parseInt(h.slice(1), 16); return `rgba(${v >> 16},${v >> 8 & 255},${v & 255},${a})`; };
	const back=(mid,edge,ray,{rays=14,at=[M,470]}={})=>{let g=x.createRadialGradient(at[0],at[1],40,at[0],at[1],620);g.addColorStop(0,mid);g.addColorStop(1,edge);x.fillStyle=g;x.fillRect(0,0,S,S);
	 x.save();x.translate(...at);x.rotate(.12);for(let i=0;i<rays;i++){const a=i/rays*Math.PI*2,w=Math.PI/rays*.52;const q=x.createRadialGradient(0,0,60,0,0,760);q.addColorStop(0,rgba(ray,.75));q.addColorStop(.75,rgba(ray,.14));q.addColorStop(1,rgba(ray,0));x.fillStyle=q;x.beginPath();x.moveTo(0,0);x.lineTo(Math.cos(a-w)*900,Math.sin(a-w)*900);x.lineTo(Math.cos(a+w)*900,Math.sin(a+w)*900);x.fill()}x.restore()};
	const glow=(X,Y,R,col,a=1)=>{x.save();x.globalCompositeOperation='lighter';const g=x.createRadialGradient(X,Y,0,X,Y,R);g.addColorStop(0,rgba(col,.85*a));g.addColorStop(.4,rgba(col,.38*a));g.addColorStop(1,rgba(col,0));x.fillStyle=g;x.fillRect(X-R,Y-R,R*2,R*2);x.restore()};
	const twinkle=(X,Y,R,col='#ffffff',a=1)=>{x.save();x.translate(X,Y);x.globalAlpha=a;x.shadowColor=col;x.shadowBlur=R*.7;x.fillStyle=col;x.beginPath();for(let i=0;i<8;i++){const q=i/8*Math.PI*2-Math.PI/2,r=i%2?R*.2:R;x[i?'lineTo':'moveTo'](Math.cos(q)*r,Math.sin(q)*r)}x.closePath();x.fill();x.restore()};
	const dust=(n,col,far=440,near=250)=>{for(let i=0;i<n;i++){const a=rnd()*Math.PI*2,r=near+rnd()*(far-near);const X=M+Math.cos(a)*r,Y=M+Math.sin(a)*r;if(rnd()<.45)twinkle(X,Y,14+rnd()*26,col,.6+rnd()*.4);else{x.fillStyle=rgba(col,.35+rnd()*.5);x.beginPath();x.arc(X,Y,3+rnd()*7,0,7);x.fill()}}};
	// h: height (or width when wide); placed by its middle
	const pic=async(n,X,Y,h,{rot=0,flip=false,wide=false,halo=null,a=1,dark=0,blur=0,shade=true,tint=null}={})=>{const i=await load(n);const k=wide?h/i.width:h/i.height,w=i.width*k,t=i.height*k;let src=i;if(tint||dark){src=document.createElement('canvas');src.width=i.width;src.height=i.height;const q=src.getContext('2d');q.drawImage(i,0,0);q.globalCompositeOperation=tint?'color':'source-atop';q.fillStyle=tint||`rgba(26,14,70,${dark})`;q.fillRect(0,0,i.width,i.height);if(tint){q.globalCompositeOperation='soft-light';q.fillStyle='rgba(255,236,150,.75)';q.fillRect(0,0,i.width,i.height);q.globalCompositeOperation='destination-in';q.drawImage(i,0,0)}}
	 x.save();x.translate(X,Y);x.rotate(rot*Math.PI/180);if(flip)x.scale(-1,1);x.globalAlpha=a;x.imageSmoothingQuality='high';const f=blur?` blur(${blur}px)`:'';
	 if(halo){x.filter='none';x.shadowColor=halo;x.shadowBlur=60;x.drawImage(src,-w/2,-t/2,w,t);x.drawImage(src,-w/2,-t/2,w,t);x.shadowBlur=0}
	 if(shade){x.shadowColor='rgba(20,8,60,.55)';x.shadowBlur=26;x.shadowOffsetY=16}if(f)x.filter=f;x.drawImage(src,-w/2,-t/2,w,t);x.restore()};
	const ground=(X,Y,w,h=w*.2,a=.4)=>{x.save();x.translate(X,Y);x.scale(1,h/w);const g=x.createRadialGradient(0,0,0,0,0,w/2);g.addColorStop(0,`rgba(22,8,60,${a})`);g.addColorStop(1,'rgba(22,8,60,0)');x.fillStyle=g;x.fillRect(-w,-w,w*2,w*2);x.restore()};
	// letters with a thick dark edge, a coloured gradient and a light upper half; they shrink until they fit into the circle
	const word=(t,X,Y,px,top,low,{rot=-4,edge=.2,white=.055,fit=true}={})=>{x.save();for(let i=0;i<40&&fit;i++){x.font=`400 ${px}px Fredoka`;const reach=x.measureText(t).width/2+px*.13+Math.abs(X-M),low=Math.abs(Y-M)+px*.42;if(Math.hypot(reach,low)<462)break;px*=.97}x.translate(X,Y);x.rotate(rot*Math.PI/180);x.font=`400 ${px}px Fredoka`;x.textAlign='center';x.textBaseline='middle';x.lineJoin='round';x.shadowColor='rgba(16,6,50,.6)';x.shadowBlur=22;x.shadowOffsetY=px*.07;x.strokeStyle=INK;x.lineWidth=px*edge+px*white*2;x.strokeText(t,0,px*.035);x.shadowColor='transparent';x.strokeStyle='#ffffff';x.lineWidth=px*white*2+px*.035;x.strokeText(t,0,0);x.strokeStyle=INK;x.lineWidth=px*.035;x.strokeText(t,0,0);const g=x.createLinearGradient(0,-px*.4,0,px*.38);g.addColorStop(0,top);g.addColorStop(1,low);x.fillStyle=g;x.fillText(t,0,0);x.restore()};
	const GOLD=['#ffef5e','#ff9a00'],GREEN=['#c8ff4a','#14b83c'],BLUE=['#7df0ff','#1a86ff'],PINK=['#ffa6e4','#ff2f9e'],WHITE=['#ffffff','#a8d4ff'],FIRE=['#ffe23c','#ff3c14'],LILAC=['#e6b8ff','#8a3cff'];
	const rim=(a,b)=>{x.save();const g=x.createLinearGradient(0,0,0,S);g.addColorStop(0,a);g.addColorStop(1,b);const v=x.createRadialGradient(M,M,400,M,M,520);v.addColorStop(0,'rgba(18,6,50,0)');v.addColorStop(1,'rgba(18,6,50,.5)');x.fillStyle=v;x.fillRect(0,0,S,S);x.fillStyle=INK;x.beginPath();x.rect(0,0,S,S);x.moveTo(M+504,M);x.arc(M,M,504,0,Math.PI*2,true);x.globalAlpha=.55;x.fill();x.globalAlpha=1;x.strokeStyle=INK;x.lineWidth=38;x.beginPath();x.arc(M,M,488,0,7);x.stroke();x.strokeStyle=g;x.lineWidth=22;x.beginPath();x.arc(M,M,489,0,7);x.stroke();x.strokeStyle='rgba(255,255,255,.55)';x.lineWidth=5;x.beginPath();x.arc(M,M,494,Math.PI*1.08,Math.PI*1.75);x.stroke();x.restore()};
	const slash=(X,Y,R,a0,a1,col,w=70)=>{x.save();x.translate(X,Y);x.shadowColor=col;x.shadowBlur=40;for(const [k,f] of [[1,rgba(col,.85)],[.55,'#ffffff']]){x.fillStyle=f;x.beginPath();const n=40;for(let i=0;i<=n;i++){const q=a0+(a1-a0)*i/n;x[i?'lineTo':'moveTo'](Math.cos(q)*R,Math.sin(q)*R)}for(let i=n;i>=0;i--){const q=a0+(a1-a0)*i/n,t=Math.sin(i/n*Math.PI)*w*k;x.lineTo(Math.cos(q)*(R-t),Math.sin(q)*(R-t))}x.closePath();x.fill()}x.restore()};
	const speed=(n,y0,y1,x0,x1,col='#ffffff')=>{x.save();x.lineCap='round';for(let i=0;i<n;i++){const y=y0+(y1-y0)*(i+.5)/n+(rnd()-.5)*30,X=x0+rnd()*60,L=(x1-x0)*(.45+rnd()*.55);const g=x.createLinearGradient(X,0,X+L,0);g.addColorStop(0,rgba(col,0));g.addColorStop(1,rgba(col,.85));x.strokeStyle=g;x.lineWidth=8+rnd()*14;x.beginPath();x.moveTo(X,y);x.lineTo(X+L,y);x.stroke()}x.restore()};
	const moon=(X,Y,R)=>{glow(X,Y,R*2.3,'#ffe9a8',.8);x.save();x.fillStyle='#fff2b8';x.beginPath();x.arc(X,Y,R,0,7);x.fill();x.fillStyle='rgba(235,200,120,.55)';for(const [a,b,r] of [[-.35,-.2,.2],[.3,.25,.26],[.1,-.5,.12],[-.3,.45,.14]]){x.beginPath();x.arc(X+a*R,Y+b*R,r*R,0,7);x.fill()}x.restore()};
	// small coloured band with a word
	const band = (t, X, Y, px, a, b, { rot = -4, ink = '#ffffff' } = {}) => {
		x.save(); x.translate(X, Y); x.rotate(rot * Math.PI / 180); x.font = `400 ${px}px Fredoka`; x.textAlign = 'center'; x.textBaseline = 'middle';
		const w = x.measureText(t).width + px * 1.0, h = px * 1.34;
		for (const s of [-1, 1]) { x.fillStyle = b; x.strokeStyle = INK; x.lineWidth = px * 0.13; x.lineJoin = 'round'; x.beginPath(); x.moveTo(s * (w / 2 - px * 0.4), -h * 0.3); x.lineTo(s * (w / 2 + px * 0.55), -h * 0.3); x.lineTo(s * (w / 2 + px * 0.22), h * 0.24); x.lineTo(s * (w / 2 + px * 0.55), h * 0.78); x.lineTo(s * (w / 2 - px * 0.4), h * 0.78); x.closePath(); x.stroke(); x.fill(); }
		x.shadowColor = 'rgba(16,6,50,.5)'; x.shadowBlur = 16; x.shadowOffsetY = 8;
		const g = x.createLinearGradient(0, -h / 2, 0, h / 2); g.addColorStop(0, a); g.addColorStop(1, b);
		x.beginPath(); x.roundRect(-w / 2, -h / 2, w, h, px * 0.3); x.strokeStyle = INK; x.lineWidth = px * 0.17; x.stroke(); x.shadowColor = 'transparent'; x.fillStyle = g; x.fill();
		x.beginPath(); x.roundRect(-w / 2 + px * 0.12, -h / 2 + px * 0.1, w - px * 0.24, h * 0.36, px * 0.2); x.fillStyle = 'rgba(255,255,255,.22)'; x.fill();
		x.strokeStyle = INK; x.lineWidth = px * 0.2; x.lineJoin = 'round'; x.strokeText(t, 0, px * 0.05); x.fillStyle = ink; x.fillText(t, 0, px * 0.03); x.restore();
	};
	// glowing ring around something, seen from a little above: half behind it, half in front
	const halo = (X, Y, rx, ry, w, cols, front) => {
		x.save(); x.lineCap = 'round'; x.shadowColor = cols[0]; x.shadowBlur = 40;
		const a0 = front ? 0 : Math.PI, a1 = a0 + Math.PI;
		for (const [k, c] of [[1, cols[0]], [0.45, cols[1]]]) { x.strokeStyle = c; x.lineWidth = w * k; x.beginPath(); x.ellipse(X, Y, rx, ry, 0, a0, a1); x.stroke(); }
		x.restore();
	};
	const spark = (pts, w, col) => { x.save(); x.lineJoin = x.lineCap = 'round'; x.shadowColor = col; x.shadowBlur = 44; for (const [k, c] of [[2.1, INK], [1.3, col], [0.55, '#ffffff']]) { x.strokeStyle = c; x.lineWidth = w * k; x.beginPath(); pts.forEach((p, i) => x[i ? 'lineTo' : 'moveTo'](...p)); x.stroke(); x.shadowColor = 'transparent'; } x.restore(); };
	const rainbow = (pts, w) => { const cols = ['#ff5f6d', '#ffb52e', '#fff06a', '#5fe07a', '#4aa8ff', '#b06bff']; x.save(); x.lineCap = 'butt'; x.lineJoin = 'round'; const n = cols.length; const at = (t) => { const [a, b, c, d] = pts, u = 1 - t; const p = [0, 1].map((i) => u ** 3 * a[i] + 3 * u * u * t * b[i] + 3 * u * t * t * c[i] + t ** 3 * d[i]); const q = [0, 1].map((i) => 3 * u * u * (b[i] - a[i]) + 6 * u * t * (c[i] - b[i]) + 3 * t * t * (d[i] - c[i])); const l = Math.hypot(...q); return [p, [-q[1] / l, q[0] / l]]; };
		const line = (off, wide, col) => { x.strokeStyle = col; x.lineWidth = wide; x.beginPath(); for (let i = 0; i <= 60; i++) { const [p, m] = at(i / 60); x[i ? 'lineTo' : 'moveTo'](p[0] + m[0] * off, p[1] + m[1] * off); } x.stroke(); };
		line(0, w + 26, INK); cols.forEach((c, i) => line((i - (n - 1) / 2) * w / n, w / n + 2, c)); x.globalAlpha = 0.35; line(-w * 0.36, w * 0.08, '#ffffff'); x.restore(); };

	return { back, glow, twinkle, dust, pic, ground, word, band, halo, spark, rainbow, rim, slash, speed, moon, rnd, x, GOLD, GREEN, BLUE, PINK, WHITE, FIRE, LILAC };
};
