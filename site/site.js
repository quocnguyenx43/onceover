{
const $ = id => document.getElementById(id), { check, draft, findPrivate } = Engine;
const esc = s => s.replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`), still = matchMedia('(prefers-reduced-motion: reduce)');

// ---------- notch ----------
const notch = $('notch'), nin = $('nin'), glyph = new Mark($('glyph'), 'rest', { width: 8 });
const N = { w: 250, h: 36, vw: 0, vh: 0, tw: 250, th: 36, raf: 0, last: 0, timer: 0 };
const small = () => innerWidth < 600 ? 210 : 250;
function paint() { notch.style.setProperty('--w', N.w + 'px'); notch.style.setProperty('--h', Math.max(32, N.h) + 'px'); notch.style.setProperty('--r', Math.min(30, 11 + N.h / 7) + 'px'); }
function spring(now) {
  const dt = Math.min(.032, (now - N.last) / 1000 || .016); N.last = now;
  for (let i = 0; i < 2; i++) for (const [p, v, t] of [['w', 'vw', 'tw'], ['h', 'vh', 'th']]) { N[v] += ((N[t] - N[p]) * 240 - N[v] * 26) * dt / 2; N[p] += N[v] * dt / 2; }
  const done = Math.abs(N.tw - N.w) + Math.abs(N.th - N.h) < .4 && Math.abs(N.vw) + Math.abs(N.vh) < 8;
  if (done) { N.w = N.tw; N.h = N.th; N.vw = N.vh = 0; }
  paint(); N.raf = done ? 0 : requestAnimationFrame(spring);
}
function fit() {
  const el = nin.firstElementChild; N.tw = el ? Math.min(N.want, innerWidth - 32) : small(); if (el) el.style.width = N.tw + 'px'; N.th = el ? el.offsetHeight : 36;
  if (still.matches) { N.w = N.tw; N.h = N.th; paint(); } else if (!N.raf) { N.last = performance.now(); N.raf = requestAnimationFrame(spring); }
}
let act = {};
function show(face, { ear = '', html = '', width = 560, close = 0, on = {}, menu = false } = {}) {
  clearTimeout(N.timer); act = on; N.want = width; notch.className = (html ? 'open' : '') + (menu ? ' menu' : '');
  $('ear').textContent = html ? '' : ear; nin.innerHTML = html ? `<div>${html}</div>` : ''; glyph.set(face); fit();
  N.from = scrollY; if (close) N.timer = setTimeout(quiet, close);
}
const quiet = () => show('rest');
const card = (title, note, buttons = '') => `<div class="txt"><b>${title}</b><small>${note}</small></div>${buttons && `<div class="row">${buttons}</div>`}`;
const later = '<button type="button" data-a="later">Later</button>', go = t => `<button type="button" class="pri" data-a="go">${t}</button>`;
nin.onclick = e => { const b = e.target.closest('[data-a],a'); if (!b) return; if (b.tagName === 'A') return quiet(); (act[b.dataset.a] || quiet)(); };
$('mark').onclick = () => notch.classList.contains('menu') ? quiet() : show('rest', { width: 280, menu: true, html: [['how', 'How it works'], ['chat', 'In a chat'], ['write', 'Describe and write'], ['band', 'Your level'], ['hide', 'Hide personal data'], ['private', 'Privacy'], ['download', 'Get Onceover']].map(([i, l]) => `<a href="#${i}">${l}</a>`).join('') });
addEventListener('keydown', e => { if (e.key === 'Escape') { if (retype) undo(); else quiet(); } });
addEventListener('pointerdown', e => { if (notch.classList.contains('menu') && !notch.contains(e.target)) quiet(); });

// ---------- the point of light ----------
const g = $('light').getContext('2d');
function send(from) {
  if (still.matches) return Promise.resolve();
  const D = Math.min(2, devicePixelRatio), T = 620, r = from.getBoundingClientRect(), a = [r.x + r.width / 2, r.y + r.height / 2]; g.canvas.width = innerWidth * D; g.canvas.height = innerHeight * D; g.scale(D, D);
  const ease = x => { x = Math.min(1, Math.max(0, x)); return x < .5 ? 4 * x ** 3 : 1 - (-2 * x + 2) ** 3 / 2; };
  return new Promise(done => { const t0 = performance.now(); requestAnimationFrame(function f(now) {
    const t = now - t0, m = $('mark').getBoundingClientRect(), b = [m.x + 22, m.y + 22], c = [a[0] + (b[0] - a[0]) * .18, a[1] + (b[1] - a[1]) * .62], at = u => [0, 1].map(i => (1 - u) ** 2 * a[i] + 2 * (1 - u) * u * c[i] + u * u * b[i]);
    g.clearRect(0, 0, innerWidth, innerHeight); if (t > T) return done();
    const u = ease(t / T), tail = ease((t - 110) / T), k = Math.min(1, t / 160, (T - t) / 120 + .2); g.lineCap = 'round';
    for (let i = 0, p = at(tail); i < 24; i++) { const z = (i + 1) / 24, q = at(tail + (u - tail) * z); g.strokeStyle = `rgba(255,${143 + 92 * z | 0},${115 + 110 * z | 0},${.75 * k * z * z})`; g.lineWidth = .4 + 1.9 * z; g.beginPath(); g.moveTo(...p); g.lineTo(...q); g.stroke(); p = q; }
    const [x, y] = at(u), s = g.createRadialGradient(x, y, 0, x, y, 16); s.addColorStop(0, `rgba(255,214,200,${.55 * k})`); s.addColorStop(1, 'rgba(255,143,115,0)'); g.fillStyle = s; g.beginPath(); g.arc(x, y, 16, 0, 7); g.fill(); g.fillStyle = `rgba(255,246,242,${k})`; g.beginPath(); g.arc(x, y, 2.4, 0, 7); g.fill(); requestAnimationFrame(f);
  }); });
}

// ---------- the sentence in the first screen ----------
$('hero').innerHTML = '<div class="mir" aria-hidden="true"></div><textarea id="line" rows="1" aria-label="Your sentence" spellcheck="false" autocomplete="off" autocapitalize="off" autocorrect="off" maxlength="160"></textarea>';
const mir = $('hero').firstChild, line = $('line'); let marks = [], retype = null, timer = 0, edit = 0;
line.value = 'I look forward to meet you.';
function draw() {
  const v = line.value; let h = '', at = 0;
  if (retype) h = esc(v.slice(0, retype.s)) + `<span class="sel">${esc(v.slice(retype.s, v.length - retype.tail))}</span>` + esc(v.slice(v.length - retype.tail));
  else { for (const m of marks) { h += esc(v.slice(at, m.s)) + `<u>${esc(v.slice(m.s, m.e))}</u>`; at = m.e; } h += esc(v.slice(at)); }
  mir.innerHTML = h + '\u200b';
}
async function look() {
  const mine = ++edit; marks = check(line.value); draw(); const m = marks.at(-1);
  if (!m) { if (line.value.trim()) show('right', { ear: 'No mistakes', close: 1800 }); return; }
  await send(mir.querySelectorAll('u')[marks.length - 1]); if (mine !== edit || retype) return;
  show('found', { html: card(esc(m.fix), esc(m.why), later + go('Retype')), on: { go: () => start(m) } });
}
function start(m) {
  retype = { s: m.s, tail: line.value.length - m.e, old: m.bad, fix: m.fix, why: m.why }; line.focus(); line.setSelectionRange(m.s, m.e); draw(); step();
  $('herotip').textContent = `Type "${m.fix}" over the selected words. Esc brings the old words back.`;
}
function step() {
  const t = line.value.slice(retype.s, line.value.length - retype.tail), f = retype.fix, typed = t === retype.old && !retype.began ? '' : t; let n = 0; while (n < typed.length && typed[n] === f[n]) n++;
  const wrong = typed.length > n; notch.classList.contains('retype') || show('write', { html: '<div class="txt"><b></b><div class="track"><span></span></div><small></small></div><div class="row"><button type="button" data-a="undo">Undo</button></div>', on: { undo } }); notch.classList.add('retype');
  nin.querySelector('b').innerHTML = esc(f.slice(0, n)) + (wrong ? `<span class="no">${esc(typed.slice(n))}</span>` : '') + `<i>${esc(f.slice(typed.length))}</i>`; nin.querySelector('small').textContent = retype.why; fit(); nin.querySelector('.track span').style.setProperty('--p', n / f.length); glyph.set(wrong ? 'found' : 'write', n / f.length);
  if (typed === f) { const done = f; retype = null; line.setSelectionRange(line.value.length, line.value.length); marks = check(line.value); draw(); show('right', { html: card(esc(done), 'Correct. You typed it yourself.'), width: 420, close: 2600 }); $('herotip').textContent = 'That is the whole idea. Now try your own sentence.'; }
}
function undo() { const v = line.value; line.value = v.slice(0, retype.s) + retype.old + v.slice(v.length - retype.tail); retype = null; marks = check(line.value); draw(); quiet(); }
line.oninput = () => {
  if (retype) { const v = line.value; retype.began = true; if (v.length < retype.s + retype.tail) { retype = null; quiet(); } else { draw(); return step(); } }
  edit++; marks = marks.filter(m => line.value.slice(m.s, m.e) === m.bad); draw(); clearTimeout(timer); timer = setTimeout(look, /[.!?]$/.test(line.value) ? 350 : 1100);
};
line.onkeydown = e => { if (e.key === 'Enter') { e.preventDefault(); look(); } };
line.onpaste = e => { if (retype) e.preventDefault(); };
draw(); setTimeout(() => { if (!edit && scrollY < innerHeight / 2) look(); }, 1500);

// ---------- the line, while you scroll ----------
const big = new Mark($('big'), 'wave', { width: 6 }), heads = [...document.querySelectorAll('.steps h2')]; let stage = -1;
function scrolled() {
  // An offer that you scroll past goes away, so that it does not cover the page.
  if (nin.firstElementChild && !retype && !nin.contains(document.activeElement) && Math.abs(scrollY - N.from) > 260) quiet();
  const r = $('how').getBoundingClientRect(), p = -r.top / (r.height - innerHeight), s = p < .3 ? 0 : p < .68 ? 1 : 2;
  if (s !== stage) { stage = s; big.set(['wave', 'rest', 'right'][s]); $('big').dataset.mark = ['found', 'rest', 'right'][s]; heads.forEach((h, i) => { h.classList.toggle('on', i === s); h.ariaHidden = i !== s; }); }
}
addEventListener('scroll', scrolled, { passive: true }); scrolled();

// ---------- chat ----------
$('say').onsubmit = e => {
  e.preventDefault(); const t = $('msg').value.trim(); if (!t) return; const p = document.createElement('p'); p.className = 'me'; p.textContent = t; $('log').append(p); while ($('log').children.length > 5) $('log').firstChild.remove(); $('msg').value = '';
  const m = check(t).filter(x => x.type === 'grammar').pop(); if (!m) return show('right', { ear: 'Sent', close: 1500 });
  setTimeout(async () => { await send(p); show('found', { html: card(`<i>${esc(t.slice(0, m.s))}</i>${esc(m.fix)}<i>${esc(t.slice(m.e))}</i>`, 'Sent. Type it right once?', later + go('Retype')), on: { go: () => again(m) } }); }, 500);
};
function again(m) {
  show('write', { html: `<div class="txt"><b>${esc(m.fix)}</b><input id="rt" aria-label="Type the correct words" placeholder="Type the correct words" autocomplete="off" autocapitalize="off" spellcheck="false"><div class="track"><span></span></div><small>${esc(m.why)}</small></div><div class="row"><button type="button" data-a="later">Skip</button></div>` });
  const i = $('rt'); i.focus({ preventScroll: true }); i.onpaste = e => e.preventDefault();
  i.oninput = () => { let n = 0; while (n < i.value.length && i.value[n] === m.fix[n]) n++; nin.querySelector('.track span').style.setProperty('--p', n / m.fix.length); glyph.set(i.value.length > n ? 'found' : 'write', n / m.fix.length); if (i.value === m.fix) show('right', { html: card(esc(m.fix), 'Correct. The sent message did not change.'), width: 440, close: 2600 }); };
}

// ---------- describe and write ----------
const IDEAS = ['xin nghỉ thứ 6, lịch sự, ngắn', 'báo đến trễ 15 phút', 'cảm ơn Anna đã giúp'];
$('ideas').innerHTML = IDEAS.map((t, i) => `<button type="button" aria-expanded="${!i}">${t}${i ? '' : `<b>${esc(draft(t, 0))}</b>`}</button>`).join('');
$('ideas').onclick = e => {
  const b = e.target.closest('button'); if (!b) return; const t = IDEAS[[...$('ideas').children].indexOf(b)]; show('think', { ear: 'Writing' });
  setTimeout(() => { for (const x of $('ideas').children) { x.querySelector('b')?.remove(); x.ariaExpanded = x === b; } const o = document.createElement('b'); o.textContent = draft(t, 0); o.style.animation = 'in .6s var(--e)'; b.append(o); show('right', { ear: 'Written', close: 1400 }); }, still.matches ? 0 : 800);
};

// ---------- level ----------
const TEXT = 'She has went to the client, and he need a update. We can discuss about the plan, but it depends of the budget.', NAMES = { 5.5: 'tense, agreement and missing "to"', 6.5: 'articles, prepositions and plurals too', 7.5: 'phrasal verbs and word choice too' };
function band(b) {
  $('bands').innerHTML = ['5.5', '6.5', '7.5'].map(x => `<button type="button" aria-pressed="${x === b}">${x}</button>`).join('');
  let h = '', at = 0, n = 0; const all = check(TEXT); for (const m of all) { const stop = m.band <= +b; n += stop; h += esc(TEXT.slice(at, m.s)) + `<u class="${stop ? '' : 'later'}" title="${esc(m.why)}">${esc(m.bad)}</u>`; at = m.e; } $('para').innerHTML = h + esc(TEXT.slice(at));
  $('bandnote').textContent = `At ${b}, ${n} of these ${all.length} mistakes stop you: ${NAMES[b]}.`;
}
$('bands').onclick = e => { const b = e.target.closest('button'); if (b) { band(b.textContent); [...$('bands').children].find(x => x.textContent === b.textContent).focus(); } };
band('5.5');

// ---------- masking ----------
const RAW = 'Write a short reply to Nguyễn Văn Mẫu. Call 0900 000 000 or write to mau@example.com.'; let hidden = false;
function secret() { let h = '', at = 0; if (hidden) { for (const p of findPrivate(RAW)) { h += esc(RAW.slice(at, p.s)) + `<mark>${p.tag}</mark>`; at = p.e; } } $('secret').innerHTML = h + esc(RAW.slice(at)); $('mask').textContent = hidden ? 'Put them back' : 'Hide details'; }
$('mask').onclick = () => { hidden = !hidden; secret(); show('right', { ear: hidden ? findPrivate(RAW).length + ' hidden' : 'Values back', close: 1600 }); }; secret();

// ---------- sky ----------
const sky = $('sky'), gl = sky.getContext('webgl', { alpha: false, antialias: false });
if (gl) {
  const sh = (t, s) => { const o = gl.createShader(t); gl.shaderSource(o, s); gl.compileShader(o); return o; }, p = gl.createProgram();
  gl.attachShader(p, sh(gl.VERTEX_SHADER, 'attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}')); gl.attachShader(p, sh(gl.FRAGMENT_SHADER, SKY)); gl.linkProgram(p);
  if (gl.getProgramParameter(p, gl.LINK_STATUS)) {
    gl.useProgram(p); gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW); gl.enableVertexAttribArray(0); gl.bindAttribLocation(p, 0, 'a'); gl.vertexAttribPointer(gl.getAttribLocation(p, 'a'), 2, gl.FLOAT, false, 0, 0);
    const U = n => gl.getUniformLocation(p, n), R = U('r'), T = U('t'); gl.uniform1f(U('night'), 1); let seen = true, k = 0;
    const paintSky = t => { gl.uniform2f(R, sky.width, sky.height); gl.uniform1f(T, (t / 32000 + .19) % 1); gl.drawArrays(gl.TRIANGLES, 0, 3); };
    const size = () => { const q = Math.min(1, 900 / Math.max(sky.clientWidth, sky.clientHeight)); sky.width = sky.clientWidth * q; sky.height = sky.clientHeight * q; gl.viewport(0, 0, sky.width, sky.height); paintSky(0); };
    new ResizeObserver(size).observe(sky); size(); const io = new IntersectionObserver(e => seen = e[0].isIntersecting); io.observe(sky);
    requestAnimationFrame(function f(t) { requestAnimationFrame(f); if (seen && !document.hidden && !still.matches && k++ % 2) paintSky(t); });
  } else sky.remove();
} else sky.remove();
addEventListener('resize', fit); N.w = N.tw = small(); paint();
}
