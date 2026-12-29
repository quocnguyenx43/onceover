{
const $ = id => document.getElementById(id), { check } = Engine;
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
const later = '<button type="button" data-a="later">Later</button>', go = t => `<button type="button" class="pri" data-a="go">${t}<kbd>tab</kbd></button>`;
nin.onclick = e => { const b = e.target.closest('[data-a],a'); if (!b) return; if (b.tagName === 'A') return quiet(); (act[b.dataset.a] || quiet)(); };
$('mark').onclick = () => notch.classList.contains('menu') ? quiet() : show('rest', { width: 280, menu: true, html: [['how', 'How it works'], [$('features') ? 'features' : 'top', 'Features'], ['download', 'Get Onceover']].map(([i, l]) => `<a href="#${i}">${l}</a>`).join('') });
addEventListener('keydown', e => {
  // Tab takes the offer in the notch. Without an offer, or from another control, it is a normal Tab.
  if (e.key === 'Tab' && !e.shiftKey && act.go && nin.firstElementChild && [document.body, $('line'), $('mark')].includes(document.activeElement)) { e.preventDefault(); return act.go(); }
  if (e.key === 'Escape') { if (retype) undo(); else quiet(); } });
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
  // As in the app: Tab writes a typo for you, and starts the retype for grammar.
  const typo = m.type === 'typo'; show('found', { html: card(esc(m.fix), esc(m.why), later + go(typo ? 'Fix' : 'Retype')), on: { go: () => typo ? fix(m) : start(m) } });
}
function fix(m) { const v = line.value; line.value = v.slice(0, m.s) + m.fix + v.slice(m.e); marks = check(line.value); draw(); if (marks.length) look(); else show('right', { ear: 'Fixed', close: 1600 }); line.focus(); }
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

// ---------- the line: a wave, once around, a tick ----------
const big = new Mark($('big'), 'wave', { width: 6 }), heads = [...document.querySelectorAll('.steps h2')]; let play = 0;
function stage(s) { big.set(['wave', 'rest', 'right'][s]); $('big').dataset.mark = ['found', 'rest', 'right'][s]; heads.forEach((h, i) => { h.classList.toggle('on', i === s); h.ariaHidden = i !== s; }); }
stage(0);
// It plays once each time the section comes into view, and rests on the tick.
new IntersectionObserver(e => { clearTimeout(play); if (!e[0].isIntersecting) return; if (still.matches) return stage(2); stage(0); play = setTimeout(() => { stage(1); play = setTimeout(() => stage(2), 2600); }, 2000); }, { threshold: .5 }).observe($('how'));
// An offer that you scroll past goes away, so that it does not cover the page.
addEventListener('scroll', () => { if (nin.firstElementChild && !retype && !nin.contains(document.activeElement) && Math.abs(scrollY - N.from) > 260) quiet(); }, { passive: true });

// ---------- features: a small Mac plays each one ----------
const btn = t => `<em>${t}</em>`, doc = t => `<div class="doc">${t}</div>`, talk = (...m) => `<div class="talk">${m.join('')}</div>`, caret = '<s></s>';
const rows = (head, items) => `<div class="rows"><strong>${head}</strong>${items.join('')}</div>`, bar = (n, w) => `<div>${n}<q style="--w:${w}%"></q></div>`, app = (n, on) => `<div>${n}<tt class="${on ? 'on' : ''}"></tt></div>`;
const levels = b => { const w = (t, x) => `<u class="${x <= b ? '' : 'later'}">${t}</u>`; return doc(`She ${w('has went', 5.5)} to get ${w('a update', 6.5)}. We will ${w('discuss about', 7.5)} it.`); };
// Each frame: the face of the mark, the notch (a short word, or title, note and button), the window, milliseconds.
const FEATURES = [
  ['Fix with Tab', 'A typo gets a red wave. Press Tab, and it is correct.', [
    ['found', '1 to fix', doc(`I sent <u>teh</u> report.<kbd>the<small>tab</small></kbd>`), 2000], ['right', 'Fixed', doc(`I sent the report.${caret}`), 1500]]],
  ['Type it again', 'Grammar stops you. Press Tab, and type over the wrong words.', [
    ['found', ['went', 'Use "went" alone for the past', 'Retype<small>tab</small>'], doc('She <u>has went</u> home.'), 2100], ['write', ['w<i>ent</i>', 'Use "went" alone for the past', '', .25], doc(`She <mark>w${caret}</mark> home.`), 450], ['write', ['we<i>nt</i>', 'Use "went" alone for the past', '', .5], doc(`She <mark>we${caret}</mark> home.`), 350], ['write', ['wen<i>t</i>', 'Use "went" alone for the past', '', .75], doc(`She <mark>wen${caret}</mark> home.`), 350], ['right', ['went', 'Right the first time', ''], doc(`She went home.${caret}`), 1700]]],
  ['After you send', 'Return is never blocked. The notch offers the sentence once the message is gone.', [
    ['rest', '', talk('<p>Is the report ready?</p>', `<footer>Yes, he need one more day${caret}</footer>`), 1500], ['found', ['<i>Yes, </i>he needs<i> one more day</i>', 'Sent. Type it right once?', 'Retype<small>tab</small>'], talk('<p>Is the report ready?</p>', '<p class="me">Yes, he need one more day</p>', '<footer></footer>'), 2700]]],
  ['Your level', 'An IELTS target decides which mistakes stop you. It is a difficulty level, not a score.', [
    ['rest', ['IELTS 5.5', 'Tense, agreement and missing "to"', ''], levels(5.5), 1700], ['rest', ['IELTS 6.5', 'Articles, prepositions and plurals too', ''], levels(6.5), 1700], ['rest', ['IELTS 7.5', 'Phrasal verbs and word choice too', ''], levels(7.5), 1700]]],
  ['Describe and write', 'Say what you need in a few words. Read the message, then press Tab to insert it.', [
    ['rest', [`Friday off, polite, short${caret}`, 'Describe what to write', ''], doc('Hi Anna,'), 1700], ['think', 'Writing', doc('Hi Anna,'), 1100], ['rest', ['Could I take this Friday off?', 'I will finish the report before then.', 'Insert'], doc('Hi Anna,'), 1900], ['right', 'Inserted', doc(`Hi Anna,<br>Could I take this Friday off? I will finish the report before then.${caret}`), 1900]]],
  ['Hide personal data', 'Names, phones, emails and keys become tags before you ask an AI. Check the list: some can be missed.', [
    ['rest', ['Hide 3 details?', 'Check it. Some data can be missed.', 'Hide'], doc('Reply to Linh Tran, 0900 000 000, linh@example.com.'), 2200], ['right', '3 hidden', doc('Reply to <b>[NAME_1]</b>, <b>[PHONE_1]</b>, <b>[EMAIL_1]</b>.'), 2200]]],
  ['Your common mistakes', 'See what you get wrong most, and practice exactly that.', [
    ['rest', '', rows('Top grammar, an example', [bar('Missing "to"', 92), bar('Verb tense', 66), bar('Articles', 40)]), 3000]]],
  ['Words to use more', 'Save a word. When you write something close, Onceover offers it.', [
    ['rest', ['a considerable amount of', 'Try your word', ''], doc(`It takes a lot of time.${caret}`), 2100], ['right', 'Used 1 of 3', doc(`It takes a considerable amount of time.${caret}`), 1900]]],
  ['Private', 'The checks run on your Mac. No account, no analytics, no network connection. Turn off any app, or pause it all.', [
    ['rest', '', rows('Apps', [app('Mail', 1), app('Notes', 1), app('Terminal', 0)]), 1900], ['off', 'Paused', rows('Apps', [app('Mail', 1), app('Notes', 1), app('Terminal', 0)]), 1700]]],
];
// The page has two layouts. In b.html the first screen plays the features, and the notch of the page answers.
if (document.body.classList.contains('all')) {
  const names = ['Try it', ...FEATURES.map(f => f[0])], play = $('play'); let now = 0, at = 0, tick = 0, chosen = false, inView = true, last = '';
  $('chips').innerHTML = names.map((n, i) => `<button type="button" aria-pressed="${!i}">${n}</button>`).join('');
  const next = () => { if (++at >= FEATURES[now - 1][2].length) { at = 0; if (!chosen) return pick(now % FEATURES.length + 1); } frame(); };
  function frame() {
    clearTimeout(tick); const [f, n, body, ms] = FEATURES[now - 1][2][at], key = Array.isArray(n) ? now + n[1] : '';
    if (key && key === last && nin.querySelector('b')) { nin.querySelector('b').innerHTML = n[0]; nin.querySelector('.track span')?.style.setProperty('--p', n[3] || 0); glyph.set(f, n[3]); if (!n[2]) nin.querySelector('.row')?.remove(); if (n[3] && !nin.querySelector('.track')) last = ''; }
    if (key && key !== last) show(f, { html: card(n[0] + (n[3] ? `<span class="track" style="display:block"><span style="--p:${n[3]}"></span></span>` : ''), n[1], n[2] && `<button type="button" class="pri" data-a="go">${n[2].replace('<small>tab</small>', '<kbd>tab</kbd>')}</button>`), on: { go: next } });
    if (!key) show(f, { ear: n }); if (n[3]) glyph.set(f, n[3]); last = key; play.innerHTML = body;
    if (inView && !still.matches) tick = setTimeout(next, ms);
  }
  function pick(i) {
    if (retype) undo(); clearTimeout(tick); clearTimeout(timer); edit++; now = i; at = 0; last = '';
    [...$('chips').children].forEach((b, k) => { b.ariaPressed = k === i; if (k === i) $('chips').scrollTo({ left: b.offsetLeft - $('chips').clientWidth / 2 + b.offsetWidth / 2, behavior: 'smooth' }); });
    $('hero').hidden = $('herotip').hidden = !!i; play.hidden = !i; $('about').textContent = i ? FEATURES[i - 1][1] : 'Onceover underlines your English mistakes in any Mac app. You type the correct words, and they stick.';
    if (i) frame(); else { quiet(); line.value = 'I look forward to meet you.'; marks = []; draw(); timer = setTimeout(look, 500); }
  }
  $('chips').onclick = e => { const b = e.target.closest('button'); if (b) { chosen = true; pick([...$('chips').children].indexOf(b)); } };
  // If nobody touches the sentence, the features play by themselves.
  $('about').textContent = 'Onceover underlines your English mistakes in any Mac app. You type the correct words, and they stick.';
  const touched = () => { chosen = true; }; line.addEventListener('focus', touched); line.addEventListener('input', touched);
  if (!still.matches) setTimeout(() => { if (!chosen && !retype && scrollY < innerHeight / 3) pick(1); }, 9000);
  new IntersectionObserver(e => { const was = inView; inView = e[0].isIntersecting; clearTimeout(tick); if (now && inView && !was) { last = ''; frame(); } else if (!inView) quiet(); }, { threshold: .3 }).observe($('demo'));
} else {
const box = $('stage'), cut = box.querySelector('.cut'), win = box.querySelector('.win'), face = new Mark(box.querySelector('.m'), 'rest', { width: 8 }); let now = 0, step2 = 0, tick = 0, chosen = false, inView = false, last = '';
$('list').innerHTML = FEATURES.map(([name, text]) => `<li><button type="button" aria-expanded="false"><b>${name}</b><span><span>${text}</span></span></button></li>`).join('');
function frame() {
  clearTimeout(tick); const [f, n, body, ms] = FEATURES[now][2][step2], isCard = Array.isArray(n);
  cut.className = 'cut' + (isCard ? ' open' : n ? ' word' : ''); cut.querySelector('.ear').textContent = isCard ? '' : n;
  if (isCard) { const key = now + n[1]; cut.querySelector('.card').innerHTML = `<div class="${key === last ? '' : 'new'}"><b>${n[0]}</b>${n[3] ? `<div class="track"><span style="--p:${n[3]}"></span></div>` : ''}<small>${n[1]}</small></div>${n[2] ? btn(n[2]) : ''}`; last = key; } else last = '';
  face.set(f, n[3]); win.innerHTML = body;
  if (inView && !still.matches) tick = setTimeout(() => { if (++step2 >= FEATURES[now][2].length) { step2 = 0; if (!chosen) return pick((now + 1) % FEATURES.length); } frame(); }, ms);
}
function pick(i) { now = i; step2 = 0; $('list').querySelectorAll('button').forEach((b, k) => b.ariaExpanded = k === i); frame(); }
// It goes through the list by itself. When you choose one, it stays there.
$('list').onclick = e => { const b = e.target.closest('button'); if (b) { chosen = true; pick([...$('list').querySelectorAll('button')].indexOf(b)); } };
pick(0); new IntersectionObserver(e => { inView = e[0].isIntersecting; clearTimeout(tick); if (inView) frame(); }, { threshold: .4 }).observe(box);
}

// ---------- download ----------
new IntersectionObserver(e => $('download').classList.toggle('seen', e[0].isIntersecting), { threshold: .45 }).observe($('download'));
// The help that people need only after the click.
$('dmg').onclick = () => show('right', { html: card('Drag it to Applications', 'If macOS blocks it: System Settings, Privacy & Security, Open Anyway.', '<button type="button" data-a="later">Close</button>') });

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
