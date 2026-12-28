// The endless desktop: a looping sky, and dust that writes a wrong sentence, repairs it and becomes the mark.
{
const TAU = Math.PI * 2, LOOP = 16, $ = id => document.getElementById(id);
const still = matchMedia('(prefers-reduced-motion: reduce)');
const mix = (a, b, t) => a + (b - a) * t;
const step = (a, b, x) => { x = Math.min(1, Math.max(0, (x - a) / (b - a))); return x * x * x * (x * (x * 6 - 15) + 10); };
const isDark = () => getComputedStyle(document.documentElement).colorScheme === 'dark' || (getComputedStyle(document.documentElement).colorScheme !== 'light' && matchMedia('(prefers-color-scheme: dark)').matches);
const fx = { hero: 1, heroTo: 1, calm: false, frozen: null, thinking: false, notch: () => ({ x: innerWidth / 2, y: 20 }) };

// ---------- sky ----------
const sky = $('bg'), gl = sky.getContext('webgl', { antialias: false, alpha: false });
let U, W = 0, H = 0, D = 1;
if (gl) {
  const sh = (type, src) => { const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s); return s; };
  const p = gl.createProgram();
  gl.attachShader(p, sh(gl.VERTEX_SHADER, 'attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}'));
  gl.attachShader(p, sh(gl.FRAGMENT_SHADER, `precision highp float;
uniform vec2 r;uniform float t,night;
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*f*(f*(f*6.-15.)+10.);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float f(vec2 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*n(p);p=mat2(1.6,1.2,-1.2,1.6)*p+7.3;a*=.5;}return s;}
void main(){
  vec2 u=gl_FragCoord.xy/r,p=vec2(u.x*r.x/r.y,u.y);
  float a=6.2831853*t;vec2 o=.55*vec2(cos(a),sin(a));          // walks a circle, so the last frame is the first
  vec2 q=vec2(f(p*1.3+o),f(p*1.3+vec2(5.2,1.3)-o));
  float w=f(p*1.1+1.9*q+vec2(o.y,-o.x)*.5);
  float y=u.y+(w-.5)*.95+(q.x-.5)*.35;
  vec3 top=mix(vec3(.035,.19,.80),vec3(.022,.075,.36),night);
  vec3 mid=mix(vec3(.07,.42,.98),vec3(.02,.12,.62),night);
  vec3 low=mix(vec3(.30,.70,1.),vec3(.05,.38,.88),night);
  vec3 sun=mix(vec3(1.,.50,.33),vec3(.86,.25,.17),night);
  vec3 c=mix(low,mid,smoothstep(.12,.52,y));c=mix(c,top,smoothstep(.5,1.02,y));
  float glow=smoothstep(.34,-.18,y)*smoothstep(.36,.66,q.y);
  c=mix(c,sun,glow*mix(.85,.62,night));
  c+=.10*smoothstep(.55,.8,w)*mix(vec3(.5,.8,1.),vec3(.1,.35,1.),night);
  c=pow(c,vec3(.86));c+=(h(gl_FragCoord.xy)-.5)/170.;
  gl_FragColor=vec4(c,1.);}`));
  gl.linkProgram(p); gl.useProgram(p);
  if (gl.getProgramParameter(p, gl.LINK_STATUS)) {
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    gl.enableVertexAttribArray(0); gl.bindAttribLocation(p, 0, 'a'); gl.vertexAttribPointer(gl.getAttribLocation(p, 'a'), 2, gl.FLOAT, false, 0, 0);
    U = { r: gl.getUniformLocation(p, 'r'), t: gl.getUniformLocation(p, 't'), n: gl.getUniformLocation(p, 'night') };
  } else sky.remove();
} else sky.remove();
let night = 1;
function drawSky(t) {
  if (!U) return;
  gl.uniform2f(U.r, sky.width, sky.height); gl.uniform1f(U.t, (t / 32) % 1); gl.uniform1f(U.n, night);
  gl.drawArrays(gl.TRIANGLES, 0, 3);
}

// ---------- dust ----------
const back = $('fxb').getContext('2d'), front = $('fxt').getContext('2d');
const COLORS = ['#ff8f73', '#ffc4b3', '#ffffff', '#ffffff', '#c8f8e2', '#8ff0c4'], WHITE = '#f4f9ff', WRONG = '#ff8a6b';
// [before, wrong part, after]: the wrong part falls out and the rest closes up.
const LINES = [['I ', 'has ', 'went'], ['Let’s discuss ', 'about ', 'it'], ['It is ', 'more ', 'better']];
let rnd = 7; const R = () => (rnd = (rnd * 16807) % 2147483647) / 2147483647;
let P = [], shapes = [], star = [];
const LINE = new Path2D(Mark.REST);
const off = document.createElement('canvas'), oc = off.getContext('2d', { willReadFrequently: true });
function sample(w, h, paint, n) {
  off.width = Math.ceil(w); off.height = Math.ceil(h); oc.fillStyle = '#fff'; paint(oc);
  const d = oc.getImageData(0, 0, off.width, off.height).data, all = [];
  for (let y = 0; y < off.height; y += 2) for (let x = 0; x < off.width; x += 2) if (d[(y * off.width + x) * 4 + 3] > 120) all.push([x + R() * 1.6, y + R() * 1.6]);
  for (let i = all.length - 1; i > 0; i--) { const j = R() * (i + 1) | 0; [all[i], all[j]] = [all[j], all[i]]; }
  return Array.from({ length: n }, (_, i) => all[i % all.length] || [w / 2, h / 2]);
}
function build() {
  rnd = 7;
  const n = W < 600 ? 2200 : 5200;
  P = Array.from({ length: n }, (_, i) => ({ x: R(), y: R(), z: R() ** 2, d: R(), f1: R() * TAU, f2: R() * TAU, k1: 1 + (R() * 2 | 0), k2: 1 + (R() * 2 | 0), u: R(), side: R() < .5 ? -1 : 1, c: i % 6 })).map((p, i) => ({ ...p, dust: i % 3 ? .03 : .12 + .6 * p.z }));
  shapes = LINES.map(([a, b, c]) => {
    let size = Math.min(W * .15, H * .26, 190);
    const font = s => `700 ${s}px ui-rounded,"SF Pro Rounded","SF Pro Display",system-ui,-apple-system,"Segoe UI",Roboto,sans-serif`;
    oc.font = font(size); const full = oc.measureText(a + b + c).width; size *= Math.min(1, W * .88 / full);
    oc.font = font(size);
    const wa = oc.measureText(a).width, wb = oc.measureText(b).width, wc = oc.measureText(c).width, w = wa + wb + wc, h = size * 1.5;
    const pts = sample(w, h, g => { g.font = font(size); g.textBaseline = 'middle'; g.fillText(a, 0, h / 2); g.fillText(b, wa, h / 2); g.fillText(c, wa + wb, h / 2); }, n);
    return pts.map(([x, y]) => { const wrong = x >= wa - size * .03 && x < wa + wb - size * .12, x0 = x - w / 2; return { x: x0, y: y - h / 2, wrong, x2: x < wa ? x0 + wb / 2 : x0 - wb / 2 }; });
  });
  const s = Math.min(W * .8, H * .6, 520);
  star = sample(s, s, g => { g.scale(s / 100, s / 100); g.lineWidth = 7; g.lineCap = 'round'; g.strokeStyle = '#fff'; g.stroke(LINE); }, n).map(([x, y]) => ({ x: x - s / 2, y: y - s / 2, c: Math.floor(x / s * 6 + R() * .9 - .45) }));
}
let ptr = { x: -999, y: -999 };
addEventListener('pointermove', e => ptr = { x: e.clientX, y: e.clientY }, { passive: true });

function dust(T, dt) {
  T = Math.max(0, T); const g = back, t = T % LOOP, shape = shapes[Math.floor(T / LOOP) % shapes.length], cx = W / 2, cy = H * .43, h = fx.hero;
  g.clearRect(0, 0, W, H);
  const spin = Math.sin((t - 12) * .5) * .10, cs = Math.cos(spin), sn = Math.sin(spin);
  const shake = t > 4.5 && t < 6.1 ? Math.sin(t * 46) * 3.2 * step(4.5, 4.8, t) : 0;
  let ink = '';
  for (let i = 0; i < P.length; i++) {
    const p = P[i], a = shape[i], s = star[i];
    // drift: whole turns per loop, so t = 16 is t = 0
    const dx = p.x * W * 1.1 - W * .05 + Math.sin(TAU * p.k1 * t / LOOP + p.f1) * (18 + 40 * p.z), dy = p.y * H * 1.1 - H * .05 + Math.cos(TAU * p.k2 * t / LOOP + p.f2) * (14 + 34 * p.z);
    let x = dx, y = dy, al = p.dust, col = WHITE, big = 0;
    if (h > .001) {
      const q = p.d, A = step(1.6 + q * .7, 3 + q * .8, t), B = step(6 + q * .15, 7.1 + q * .3, t), C = step(9.4 + q * .6, 10.7 + q * .7, t), E = step(13.4 + q * .7, 14.9 + q * 1.1, t);
      x = mix(x, cx + a.x + (a.wrong ? shake : 0), A); y = mix(y, cy + a.y, A); al = mix(al, .95, A);
      if (a.wrong) {
        const fall = Math.max(0, Math.min(1, (t - 5.9 - q * .5) / 1.6)), f = fall * fall;
        if (t > 4.4 + q * .3 && t < 9.6 + q) col = WRONG;
        x = mix(x, cx + a.x * 1.15 + Math.sin(p.f1) * 90, f); y = mix(y, H * .84 + (p.y - .5) * 90, f); al = mix(al, .28, f);
      } else x = mix(x, cx + a.x2, B);
      const curl = Math.sin(Math.PI * A) * (1 - A) * 80 + Math.sin(Math.PI * C) * 70 + Math.sin(Math.PI * E) * 60;
      x = mix(x, cx + s.x * cs - s.y * sn, C); y = mix(y, cy + s.x * sn + s.y * cs, C); al = mix(al, .95, C);
      if (C > .5 && E < .6) col = COLORS[Math.max(0, Math.min(5, s.c))];
      x = mix(x, dx, E); y = mix(y, dy, E); al = mix(al, p.dust, E); big = A * (1 - E);
      x += Math.cos(p.f1) * curl; y += Math.sin(p.f1) * curl;
      const ex = x - ptr.x, ey = y - ptr.y, m = ex * ex + ey * ey;
      if (m < 8100) { const l = Math.sqrt(m) || 1, k = (1 - l / 90) ** 2 * 38; x += ex / l * k; y += ey / l * k; }
    }
    if (h < .999) {
      // with a window open the dust only drifts, far away
      al = mix(p.dust * .5, al, h);
    }
    if (al < .02) continue;
    const size = .9 + p.z * 1.7 + big * .75;
    if (col !== ink) g.fillStyle = ink = col;
    g.globalAlpha = al; g.fillRect(x - size / 2, y - size / 2, size, size);
  }
  g.globalAlpha = 1;
}

// ---------- the drop: one point of light goes from a new mistake to the mark ----------
let drop = null, dots = [], dirty = false;
const ease = x => { x = Math.min(1, Math.max(0, x)); return x < .5 ? 4 * x ** 3 : 1 - (-2 * x + 2) ** 3 / 2; };
const rgb = u => { const A = [255, 143, 115], B = [255, 255, 255], C = [143, 240, 196], [p, q, k] = u < .5 ? [A, B, u * 2] : [B, C, u * 2 - 1]; return p.map((v, i) => Math.round(mix(v, q[i], k))).join(','); };
fx.FLIGHT = 620;
// Returns how long to wait before the notch answers.
fx.send = (x, y) => { if (still.matches || fx.calm || drop) return 0; drop = { x, y, t: 0 }; return fx.FLIGHT; };

// A few slow motes under the notch when the answer is right.
fx.burst = () => {
  if (still.matches || fx.calm) return; const n = fx.notch();
  for (let i = 0; i < 14; i++) { const a = Math.random() * Math.PI, v = 40 + Math.random() * 130; dots.push({ x: n.x, y: n.y, vx: Math.cos(a) * v * 1.4, vy: Math.sin(a) * v, t: -Math.random() * .12, life: 1 + Math.random() * .8, s: 1 + Math.random() * 1.6, u: Math.random() * .5 + .5 }); }
};
function sparks(dt) {
  if (!drop && !dots.length && !dirty) return;
  const g = front; g.clearRect(0, 0, W, H); dirty = !!drop || dots.length > 0;
  if (drop) {
    const d = drop, n = fx.notch(), T = fx.FLIGHT / 1000; d.t += dt;
    const at = u => { const v = 1 - u, cx = mix(d.x, n.x, .18), cy = mix(d.y, n.y, .62); return [v * v * d.x + 2 * v * u * cx + u * u * n.x, v * v * d.y + 2 * v * u * cy + u * u * n.y]; };
    const u = ease(d.t / T), tail = ease((d.t - .11) / T), show = Math.min(1, d.t / .16) * Math.min(1, Math.max(0, (T + .06 - d.t) / .16));
    // a tail that gets thinner, then the soft point
    g.lineCap = 'round';
    for (let i = 0, p = at(tail); i < 24; i++) { const k = (i + 1) / 24, q = at(mix(tail, u, k)); g.strokeStyle = `rgba(255,${mix(143, 235, k) | 0},${mix(115, 225, k) | 0},${.75 * show * k * k})`; g.lineWidth = .4 + 1.9 * k; g.beginPath(); g.moveTo(...p); g.lineTo(...q); g.stroke(); p = q; }
    const [x, y] = at(u), glow = g.createRadialGradient(x, y, 0, x, y, 15); glow.addColorStop(0, `rgba(255,214,200,${.5 * show})`); glow.addColorStop(.25, `rgba(255,160,135,${.18 * show})`); glow.addColorStop(1, 'rgba(255,143,115,0)');
    g.fillStyle = glow; g.beginPath(); g.arc(x, y, 15, 0, TAU); g.fill(); g.fillStyle = `rgba(255,246,242,${show})`; g.beginPath(); g.arc(x, y, 2.3, 0, TAU); g.fill();
    if (d.t > T + .08) drop = null;
  }
  dots = dots.filter(d => (d.t += dt) < d.life);
  for (const d of dots) { if (d.t < 0) continue; d.x += d.vx * dt; d.y += d.vy * dt; d.vx *= .965; d.vy = d.vy * .965 + 12 * dt; const u = d.t / d.life; g.fillStyle = `rgba(${rgb(d.u)},${(1 - u) ** 1.5})`; g.beginPath(); g.arc(d.x, d.y, d.s * (1 - u * .5), 0, TAU); g.fill(); }
}

function size() {
  W = innerWidth; H = innerHeight; D = Math.min(2, devicePixelRatio || 1);
  for (const c of [back, front]) { c.canvas.width = W * D; c.canvas.height = H * D; c.setTransform(D, 0, 0, D, 0, 0); }
  const k = Math.min(1, 900 / Math.max(W, H)); sky.width = Math.round(W * k); sky.height = Math.round(H * k); gl?.viewport(0, 0, sky.width, sky.height);
  build(); theme();
}
function theme() { night = isDark() ? 1 : 0; if (quiet()) poster(); }
const quiet = () => still.matches || fx.calm;
// With less motion the desktop is one still picture.
function poster() { fx.hero = fx.heroTo; drawSky(6); dust(12, 0); }
let last = 0, T = 0, base = 0, frame = 0;
fx.render = (time, dt = 0) => { fx.hero = Math.abs(fx.heroTo - fx.hero) < .002 ? fx.heroTo : mix(fx.hero, fx.heroTo, Math.min(1, dt * 3.4)); if (frame++ % 2 === 0 || !dt) drawSky(time); dust(time - base, dt); sparks(dt); };
function loop(now) {
  requestAnimationFrame(loop);
  const dt = Math.min(.05, (now - last) / 1000); last = now;
  if (quiet() || fx.frozen !== null || document.hidden) return;
  T += dt; fx.render(T, dt);
}
fx.setHero = on => { if (on && !fx.heroTo) base = T - 1; fx.heroTo = on ? 1 : 0; if (quiet()) poster(); };
fx.setCalm = v => { fx.calm = v; if (quiet()) { front.clearRect(0, 0, W, H); poster(); } };
fx.LOOP = LOOP;
addEventListener('resize', size);
new MutationObserver(theme).observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', theme);
size(); T = 1.2; fx.render(T);
requestAnimationFrame(loop);
globalThis.fx = fx;
}
