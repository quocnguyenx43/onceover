// The Onceover mark: one line that starts as an error wave, goes once around, and ends as a tick.
{
const N = 120, NS = 'http://www.w3.org/2000/svg', RAD = Math.PI / 180;
// A turn at a steady rate with soft starts and ends, so the curvature never jumps.
const turn = (a, b, x, r = .45) => { x = Math.min(1, Math.max(0, (x - a) / (b - a))); const k = 1 / (1 - r), f = u => u < r ? k * (u / 2 - r / (2 * Math.PI) * Math.sin(Math.PI * u / r)) : k * (u - r / 2); return x <= 1 - r ? f(x) : 1 - f(1 - x); };
// Walk along a heading, then fit the line in the 100 box and space the points evenly.
function draw(heading, tall = 1, slant = 0, box = 88) {
  let x = 0, y = 0; const raw = [[0, 0]];
  for (let i = 0; i < 1200; i++) { const h = heading((i + .5) / 1200) * RAD; x += Math.cos(h); y -= Math.sin(h); raw.push([x - slant * y * tall, y * tall]); }
  return even(raw, box);
}
function even(raw, box) {
  const X = raw.map(p => p[0]), Y = raw.map(p => p[1]), x0 = Math.min(...X), x1 = Math.max(...X), y0 = Math.min(...Y), y1 = Math.max(...Y), k = box / Math.max(x1 - x0, y1 - y0), p = raw.map(([x, y]) => [50 + k * (x - (x0 + x1) / 2), 50 + k * (y - (y0 + y1) / 2)]);
  const L = [0]; for (let i = 1; i < p.length; i++) L.push(L[i - 1] + Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]));
  let j = 0; return Array.from({ length: N }, (_, i) => { const d = L.at(-1) * i / (N - 1); while (j < L.length - 2 && L[j + 1] < d) j++; const u = (d - L[j]) / (L[j + 1] - L[j] || 1); return [p[j][0] + (p[j + 1][0] - p[j][0]) * u, p[j][1] + (p[j + 1][1] - p[j][1]) * u]; });
}
const line = f => Array.from({ length: 1201 }, (_, i) => f(i / 1200));
const PTS = {
  rest: draw(s => 42 - 84 * turn(0, .17, s) + 402 * turn(.09, .77, s, .32) + 62 * turn(.63, 1, s), 1.8, .1),
  tick: draw(s => -46 + 100 * turn(.2, .46, s), 1.05, 0, 76),
  wave: even(line(u => [u * 88, -13 * Math.sin(u * Math.PI * 4)]), 88),
  orbit: even(line(u => { const a = u * 2 * Math.PI, k = 1 + Math.sin(a) ** 2; return [44 * Math.cos(a) / k, 52 * Math.sin(a) * Math.cos(a) / k]; }), 86),
};
const toPath = p => 'M' + p.map(q => q[0].toFixed(2) + ' ' + q[1].toFixed(2)).join('L');
const calm = () => matchMedia('(prefers-reduced-motion: reduce)').matches || document.body.classList.contains('calm');
let n = 0; const all = new Set;
class Mark {
  constructor(host, state = 'rest', { width = 7 } = {}) {
    const id = 'mk' + n++; this.host = host; this.state = state; this.k = 1; this.p = PTS[state === 'think' ? 'orbit' : state].map(p => [...p]); this.v = this.p.map(() => [0, 0]);
    host.classList.add('mark');
    host.innerHTML = `<svg viewBox="0 0 100 100" aria-hidden="true"><defs><linearGradient id="${id}" gradientUnits="userSpaceOnUse" x1="6" y1="0" x2="94" y2="0"><stop class="c1"/><stop class="c2" offset=".48"/><stop class="c3" offset="1"/></linearGradient></defs><path class="line" stroke="url(#${id})" stroke-width="${width}"/><path class="run" pathLength="1" stroke="url(#${id})" stroke-width="${width}"/></svg>`;
    [this.line, this.run] = host.querySelectorAll('path'); this.set(state); all.add(this); this.draw(0);
  }
  // progress: 0 is the wave, 1 is the tick
  set(state, progress) { this.state = state; this.progress = progress; this.host.dataset.mark = state; if (calm()) { this.p = this.goal(0); this.path(); } }
  goal() { const a = PTS[{ think: 'orbit', found: 'wave', right: 'tick', off: 'rest' }[this.state] || this.state]; if (this.state !== 'write') return a || PTS.rest; const u = this.progress || 0; return PTS.wave.map((p, i) => [p[0] + (PTS.tick[i][0] - p[0]) * u, p[1] + (PTS.tick[i][1] - p[1]) * u]); }
  draw(t, dt = .016) {
    const g = this.goal(), live = this.state !== 'off', amp = { rest: .5, wave: 2, found: 2 }[this.state] || 0;
    for (let i = 0; i < N; i++) for (const j of [0, 1]) {
      const to = (g[i] || PTS.rest[i])[j] + (j && live ? Math.sin(t * 2.1 - i * .08) * amp : 0);
      this.v[i][j] += ((to - this.p[i][j]) * 110 - this.v[i][j] * 20) * dt; this.p[i][j] += this.v[i][j] * dt;
    }
    this.path();
  }
  path() { const p = this.p; let d = `M${p[0][0].toFixed(2)} ${p[0][1].toFixed(2)}`; for (let i = 1; i < N - 1; i++) d += `Q${p[i][0].toFixed(2)} ${p[i][1].toFixed(2)} ${((p[i][0] + p[i + 1][0]) / 2).toFixed(2)} ${((p[i][1] + p[i + 1][1]) / 2).toFixed(2)}`; d += `L${p[N - 1][0].toFixed(2)} ${p[N - 1][1].toFixed(2)}`; this.line.setAttribute('d', d); this.run.setAttribute('d', d); }
}
let last = 0;
requestAnimationFrame(function tick(now) { requestAnimationFrame(tick); const dt = Math.min(.03, (now - last) / 1000); last = now; if (document.hidden || calm()) return; for (const m of all) if (!m.host.isConnected) all.delete(m); else if (m.host.offsetParent !== null || m.host.closest('#notch')) m.draw(now / 1000, dt); });
Object.assign(Mark, { PTS, REST: toPath(PTS.rest) });
globalThis.Mark = Mark;
}
