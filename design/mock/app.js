{
const $ = id => document.getElementById(id), { check, nextWords, draft, findPrivate } = Engine;
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
const words = t => (t.match(/[\w'’]+/g) || []).length;
const reduced = matchMedia('(prefers-reduced-motion: reduce)');

// ---------- state ----------
const S = {
  on: true, typos: true, grammar: true, practice: true, when: 'end', help: 'copy', band: '6.5', next: false, motion: 'full', history: true, sentences: false, login: true, pausedUntil: 0,
  apps: { Mail: 'on', 'Team chat': 'on', 'AI chat': 'on', Terminal: 'off', 'Code editor': 'off' },
  dict: ['Lumin', 'kubectl', 'ngrok'],
  vocab: [
    { w: 'a considerable amount of', mean: 'a large quantity of', eg: 'It takes a considerable amount of time.', near: 'a lot of', uses: 1 },
    { w: 'carry out', mean: 'do or complete a task', eg: 'We will carry out the test on Monday.', near: '\\bdo (?:the|a) (?:test|plan|survey)', uses: 2 },
    { w: 'in the long run', mean: 'over a long period', eg: 'It saves money in the long run.', near: 'after a long time', uses: 3 }],
  keys: { jump: 'Ctrl+Alt+J', practice: 'Ctrl+Alt+P', write: 'Ctrl+Alt+Space', vocab: 'Ctrl+Alt+V', mask: 'Ctrl+Alt+M' },
  live: { typo: {}, grammar: {}, phrase: {}, words: 0, retyped: 0, first: 0, log: [] }, sample: true, streak: 0,
};
let over = {}; // settings a scene borrows while it plays
const opt = k => k in over ? over[k] : S[k];
const put = (k, v) => { delete over[k]; S[k] = v; apply(); };
const paused = () => S.pausedUntil > Date.now();
const nice = k => k.replace('Ctrl+', '⌃').replace('Alt+', '⌥').replace('Meta+', '⌘').replace('Shift+', '⇧');
const stops = (m, ed) => opt('practice') && m.type === 'grammar' && S.apps[ed.app] === 'on' && (opt('band') === 'none' || m.band <= +opt('band'));

// ---------- notch ----------
const N = { view: 'quiet', w: 270, h: 34, vw: 0, vh: 0, tw: 270, th: 34, raf: 0, timer: 0 };
const notch = $('notch'), nin = $('nin'), glyph = new Mark($('glyph'), 'rest', { width: 8 });
const FACE = { thinking: 'think', found: 'found', practice: 'found', correct: 'right', off: 'off' };
fx.notch = () => { const r = $('mark').getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2 }; };
const base = () => innerWidth < 600 ? 230 : 330;
function spring(now) {
  const dt = Math.min(.032, (now - N.last) / 1000 || .016); N.last = now;
  for (let i = 0; i < 2; i++) for (const [p, v, t] of [['w', 'vw', 'tw'], ['h', 'vh', 'th']]) { N[v] += ((N[t] - N[p]) * 240 - N[v] * 26) * dt / 2; N[p] += N[v] * dt / 2; }
  const done = Math.abs(N.tw - N.w) + Math.abs(N.th - N.h) + Math.abs(N.vw) * .02 + Math.abs(N.vh) * .02 < .4;
  if (done) { N.w = N.tw; N.h = N.th; N.vw = N.vh = 0; }
  paintNotch(); N.raf = done ? 0 : requestAnimationFrame(spring);
}
function paintNotch() { notch.style.setProperty('--w', N.w + 'px'); notch.style.setProperty('--h', Math.max(30, N.h) + 'px'); notch.style.setProperty('--r', Math.min(30, 11 + N.h / 7) + 'px'); }
function resizeNotch() {
  const el = nin.querySelector(':scope > :not(.out)');
  N.tw = el ? Math.min(N.want, innerWidth - 40) : base(); if (el) el.style.width = N.tw + 'px';
  N.th = el ? el.offsetHeight : 34;
  if (opt('motion') === 'less' || reduced.matches) { N.w = N.tw; N.h = N.th; paintNotch(); } else if (!N.raf) { N.last = performance.now(); N.raf = requestAnimationFrame(spring); }
}
// Every notch state goes through here.
function show(view, { ear = '', html = '', width = 480, close = 0 } = {}) {
  clearTimeout(N.timer); N.view = view; N.want = width;
  notch.className = 'is-' + view + (html ? ' open' : '');
  $('ear').textContent = html ? '' : ear;
  const old = nin.firstElementChild; nin.innerHTML = html ? `<div class="v-${view}">${html}</div>` : '';
  if (old && !reduced.matches && opt('motion') !== 'less') { old.querySelectorAll('[id]').forEach(e => e.removeAttribute('id')); old.className += ' out'; old.inert = true; nin.append(old); setTimeout(() => old.remove(), 180); }
  nin.querySelectorAll(':scope > :not(.out) .in').forEach(reveal);
  if (view !== 'retype') glyph.set(FACE[view] || 'rest');
  document.body.dataset.mode = view === 'thinking' ? 'think' : R ? 'type' : '';
  fx.thinking = view === 'thinking';
  resizeNotch();
  if (close) N.timer = setTimeout(quiet, close);
}
function quiet() {
  R = R && R.typed ? R : null;
  const off = !opt('on') || paused() || (cur && S.apps[cur.app] === 'off');
  show(off ? 'off' : 'quiet', { ear: paused() ? 'Paused' : off ? 'Off here' : '' });
}
const count = ed => { const n = ed.marks.length; show('found', { ear: n === 1 ? '1 to fix' : n + ' to fix', close: 6000 }); };
const btn = (act, label, key = '', pri = '') => `<button type="button" data-act="${act}" class="${pri}">${label}${key ? `<kbd>${key}</kbd>` : ''}</button>`;
const card = (text, buttons) => `<div class="card"><div class="txt">${text}</div><div class="row">${buttons}</div></div>`;
// Words come into focus one after another.
function reveal(el) {
  let i = 0; const walk = document.createTreeWalker(el, NodeFilter.SHOW_TEXT), list = []; while (walk.nextNode()) list.push(walk.currentNode);
  for (const t of list) t.replaceWith(...t.data.split(/(\s+)/).filter(Boolean).map(w => { if (/^\s/.test(w)) return w; const s = document.createElement('span'); s.className = 'w'; s.style.setProperty('--i', i++); s.textContent = w; return s; }));
}

// ---------- editor ----------
let cur = null, R = null; // R is the retype in progress
class Ed {
  constructor(root, app, label) {
    Object.assign(this, { root, app, marks: [], known: new Set, ign: new Set, offered: new Set, seen: new Set, active: null, hintAt: 0, skip: -1, undo: null, ghost: '', auto: false, drawn: new Set, reading: null });
    root.innerHTML = `<div class="mir" aria-hidden="true"></div><textarea id="${root.id}-t" aria-label="${label}" spellcheck="false" autocomplete="off" autocapitalize="off" autocorrect="off" rows="1"></textarea><button type="button" class="chip" hidden></button>`;
    [this.mir, this.ta, this.chip] = root.children;
    this.chip.onpointerdown = e => e.preventDefault();
    this.chip.onclick = () => { this.accept(); this.ta.focus(); };
    this.ta.oninput = e => this.input(e.data);
    this.ta.onfocus = () => { cur = this; };
    this.ta.onclick = () => { const m = this.markAt(this.ta.selectionStart); if (m) { this.activate(m); popup(this, m); } };
    this.ta.onpointermove = e => this.hover(e);
    this.ta.onpaste = e => { if (R?.ed === this) { e.preventDefault(); toast('Paste is off while you practise'); } };
    this.ta.onblur = () => { this.skip = -1; };
  }
  get v() { return this.ta.value; }
  set(text) { this.reset(); this.ta.value = text; this.ta.setSelectionRange(text.length, text.length); this.scan(); }
  reset() { this.checked = ''; clearTimeout(this.t4); clearTimeout(this.t1); clearTimeout(this.t2); clearTimeout(this.t3); this.known.clear(); this.ign.clear(); this.offered.clear(); this.seen.clear(); this.drawn.clear(); this.reading = null; this.active = this.undo = null; this.ghost = ''; this.skip = -1; if (R?.ed === this) R = null; }
  key(m) { return (m.bad + '>' + m.fix).toLowerCase(); }
  enabled() { return opt('on') && !paused() && S.apps[this.app] !== 'off'; }
  scan() {
    const all = this.enabled() ? check(this.v, S.dict) : [];
    this.marks = all.filter(m => !this.ign.has(this.key(m)) && (m.type === 'typo' ? opt('typos') && !(m.s < this.skip && this.skip <= m.e) : opt('grammar') && this.known.has(this.key(m))));
    if (this.active) this.active = this.marks.find(m => this.key(m) === this.key(this.active) && Math.abs(m.s - this.active.s) < 40) || null;
    this.paint(); return all;
  }
  input(data) {
    cur = this; this.undo = this.reading = null; $('pop').hidden = true;
    if (R?.ed === this) { this.skip = -1; return follow(); }
    const c = this.ta.selectionStart; this.skip = c;
    this.scan(); this.guess();
    const typo = this.marks.filter(m => m.type === 'typo' && !this.seen.has(this.key(m))).pop();
    if (typo) { this.seen.add(this.key(typo)); this.activate(typo); count(this); }
    else if (N.view === 'practice') quiet();
    clearTimeout(this.t1); clearTimeout(this.t2); clearTimeout(this.t4);
    if (!this.enabled()) return quiet();
    if (/[.!?\n]/.test(data || '')) this.think(true); else if (this.v.trim()) this.t1 = setTimeout(() => this.think(false), 1000);
  }
  // The slow check: harder grammar, after a sentence or a pause.
  think(end) {
    const before = this.v; if (!before.trim() || (!end && before === this.checked)) return; this.checked = before;
    // A pause is checked in silence. Only a finished sentence shows that the app is reading.
    if (end) show('thinking', { ear: 'Checking' });
    const from = before.slice(0, -1).search(/[^.!?\n]*$/); if (end) { this.reading = [from, before.length]; this.paint(); }
    this.t2 = setTimeout(() => {
      this.reading = null; if (this.v !== before) return;
      const old = new Set(this.known); for (const m of check(before, S.dict)) if (m.type === 'grammar') this.known.add(this.key(m));
      this.scan();
      if (end) { S.live.words += words(before.split(/[.!?\n]+/).filter(Boolean).pop() || ''); }
      const fresh = this.marks.filter(m => m.type === 'grammar' && !old.has(this.key(m)));
      for (const m of fresh) record(m);
      const stop = this.marks.filter(m => stops(m, this) && !this.offered.has(this.key(m)) && (fresh.includes(m) || end)).pop();
      const now = opt('when') === 'now' || (opt('when') === 'end' && end);
      if (stop && now) { this.offered.add(this.key(stop)); this.activate(stop); return this.tell(stop, () => offer(this, stop)); }
      const m = stop || fresh.pop();
      if (m) { this.activate(m); return this.tell(m, () => count(this)); }
      if (vocabTip(before, end)) return;
      if (end) quiet();
    }, end ? 620 : 0);
  }
  // Light leaves the mistake, and the notch answers when it arrives.
  tell(m, then) {
    const u = this.mir.querySelector(`u[data-i="${this.marks.indexOf(m)}"]`), r = u?.getBoundingClientRect(), v = this.v, id = tour.id;
    const wait = r ? fx.send(r.x + r.width / 2, r.y + r.height / 2) : 0;
    if (wait && N.view === 'thinking') show('quiet');
    this.t4 = setTimeout(() => { if (this.v === v && !R && id === tour.id) then(); }, wait);
  }
  activate(m) { this.active = m; this.hintAt = Date.now(); clearTimeout(this.t3); this.t3 = setTimeout(() => this.paint(), 5050); this.paint(); }
  hint() { return this.active && Date.now() - this.hintAt < 5000 && !stops(this.active, this) && !R; }
  markAt(i) { return this.marks.find(m => m.s <= i && i <= m.e); }
  guess() { this.ghost = opt('next') && !opt('practice') && this.enabled() && this.ta.selectionStart === this.v.length ? nextWords(this.v) : ''; this.paint(); }
  replace(s, e, text) { const d = text.length - (e - s), c = this.ta.selectionStart; this.ta.value = this.v.slice(0, s) + text + this.v.slice(e); const n = c >= e ? c + d : c > s ? s + text.length : c; this.ta.setSelectionRange(n, n); }
  accept(one) {
    if (this.hint()) {
      const m = this.active; this.replace(m.s, m.e, m.fix); if (m.type === 'typo') record(m);
      this.undo = { s: m.s, old: m.bad, fix: m.fix, m }; this.active = null; this.skip = -1; this.scan();
      const near = this.marks.filter(x => !stops(x, this)).pop();
      if (near) { this.activate(near); count(this); } else { show('correct', { ear: 'Fixed', close: 1100 }); }
      return true;
    }
    if (this.ghost) { const g = one ? this.ghost.match(/^\s*\S+/)[0] : this.ghost; this.ta.value += g; this.ta.setSelectionRange(this.v.length, this.v.length); this.ghost = one ? this.ghost.slice(g.length) : ''; this.paint(); return true; }
    return false;
  }
  ignore(m = this.active) { if (!m) return; this.ign.add(this.key(m)); this.active = null; this.scan(); quiet(); }
  hover(e) {
    const hit = [...this.mir.querySelectorAll('u')].find(u => [...u.getClientRects()].some(r => e.clientX >= r.left && e.clientX <= r.right && e.clientY >= r.top - 4 && e.clientY <= r.bottom + 6));
    clearTimeout(this.th); if (hit && !R) { const m = this.marks[+hit.dataset.i]; if (m) this.th = setTimeout(() => popup(this, m), 420); }
  }
  point() { const c = this.mir.querySelector('.car') || this.mir, r = c.getBoundingClientRect(), b = this.root.getBoundingClientRect(); return { x: Math.min(b.right, r.left + (c === this.mir ? 200 : 0)), y: Math.min(b.bottom, r.top + 16) }; }
  paint() {
    const v = this.v, sel = R?.ed === this ? [R.s, v.length - R.tail] : null, c = this.ta.selectionStart;
    const cut = new Set([0, v.length, c]); for (const m of this.marks) cut.add(m.s).add(m.e); if (sel) cut.add(sel[0]).add(sel[1]); const rd = this.reading; if (rd) cut.add(rd[0]).add(Math.min(rd[1], v.length));
    const pts = [...cut].sort((a, b) => a - b), fresh = new Set; let h = '';
    const car = '<b class="car"></b>', live = this.auto && cur === this;
    pts.forEach((a, k) => {
      if (a === c) h += live ? car : '<b class="car" style="visibility:hidden"></b>';
      const b = pts[k + 1]; if (b === undefined) return;
      let t = esc(v.slice(a, b)); if (sel && a >= sel[0] && b <= sel[1]) t = `<span class="sel">${t}</span>`; if (rd && a >= rd[0]) t = `<span class="read">${t}</span>`;
      const i = this.marks.findIndex(m => m.s <= a && b <= m.e), m = this.marks[i];
      const born = m && !this.drawn.has(this.key(m)); if (born) fresh.add(this.key(m));
      h += m && !sel ? `<u data-i="${i}" class="${born ? 'born ' : ''}${m.type}${m === this.active ? ' act' : ''}${opt('practice') && m.type === 'grammar' && !stops(m, this) ? ' above' : ''}">${t}</u>` : t;
    });
    this.mir.innerHTML = h + (this.ghost ? `<em>${esc(this.ghost)}</em>` : '') + '\u200b';
    if (!sel) setTimeout(() => fresh.forEach(k => this.drawn.add(k)), 420);
    const u = this.hint() && this.mir.querySelector('.act'); this.chip.hidden = !u;
    if (u) {
      this.chip.innerHTML = `${esc(this.active.fix)}<kbd>tab</kbd>`; const r = u.getBoundingClientRect(), b = this.root.getBoundingClientRect();
      const up = this.root.closest('.composer');
      this.chip.style.left = Math.max(4, Math.min(r.left - b.left + this.root.scrollLeft, b.width - this.chip.offsetWidth - 6)) + 'px';
      this.chip.style.top = (up ? r.top - b.top - 38 : r.bottom - b.top + this.root.scrollTop + 10) + 'px';
    }
  }
}
function toast(t) { const v = N.view; if (v === 'practice' || v === 'retype') { const p = nin.querySelector('p'); if (p) p.textContent = t; } else show('found', { ear: t.slice(0, 22), close: 2500 }); }

// ---------- practice ----------
const reason = m => m.why;
function offer(ed, m) {
  const h = opt('help'), line = h === 'copy' ? `<div class="big in">${esc(m.fix)}</div><p>${esc(reason(m))}</p>` : h === 'hint' ? `<div class="big in">Starts with "${esc(m.fix[0])}"</div><p>${esc(reason(m))}</p>` : '<div class="big in">There is a mistake here</div><p>Find it and type it again.</p>';
  show('practice', { width: 570, close: 6000, html: card(line, btn('later', 'Later') + btn('jump', 'Retype', nice(S.keys.jump), 'pri')) });
}
function jump(ed = cur) {
  if (!ed || R) return;
  const m = ed.active && ed.marks.includes(ed.active) ? ed.active : ed.marks.filter(x => stops(x, ed)).pop() || ed.marks[ed.marks.length - 1];
  if (!m) return show('quiet', { ear: 'Nothing to fix', close: 1800 });
  if (!stops(m, ed)) { ed.activate(m); popup(ed, m); return; }
  R = { ed, m, s: m.s, tail: ed.v.length - m.e, orig: m.bad, target: m.fix, typed: '', back: ed.ta.selectionStart, red: false, head: ed.v.slice(0, m.s) };
  $('pop').hidden = true;
  if (!ed.auto) ed.ta.focus(); ed.ta.setSelectionRange(m.s, m.e); ed.paint(); progress();
}
function follow() {
  const ed = R.ed, v = ed.v;
  if (!v.startsWith(R.head) || v.length < R.s + R.tail) { R = null; ed.scan(); return quiet(); }
  R.typed = v.slice(R.s, v.length - R.tail); ed.paint(); judge();
}
function judge() {
  const ok = R.typed === R.target, open = opt('help') !== 'copy';
  if (!R.target.startsWith(R.typed) && !(open && R.typed)) R.red = true;
  progress(); clearTimeout(R.t);
  if (ok && !open) return correct();
  // Hint and Test: any correct answer passes after a short pause.
  if (open && !R.ed && ok) return correct();
  if (open && R.ed && words(R.typed) >= words(R.orig) - 1 && R.typed.trim() !== R.orig) R.t = setTimeout(() => { if (!R) return; const at = check(R.ed.v, S.dict).some(m => m.s < R.s + R.typed.length && m.e > R.s); if (!at && R.typed.trim().length >= R.target.length * .6) correct(); else { R.red = true; progress(true); } }, 1000);
}
function letters() {
  const { typed: t, target: g } = R, h = opt('help');
  if (h !== 'copy') return `<span>${esc(t) || '<span class="todo">Type it again</span>'}</span>`;
  let out = '', bad = false; for (let i = 0; i < Math.max(t.length, g.length); i++) { const c = i < t.length ? t[i] : g[i], k = i >= t.length ? 'todo' : t[i] === g[i] && !bad ? 'ok' : (bad = true, 'no'); out += `<span class="${k}${i === t.length - 1 ? ' last' : ''}">${c === ' ' ? (k === 'no' ? '&nbsp;' : ' ') : esc(c)}</span>`; } return out;
}
function progress(wrong) {
  const ctx = R.around ? `<span class="dim">${esc(R.around[0])}</span>` : '', end = R.around ? `<span class="dim">${esc(R.around[1])}</span>` : '';
  const p = wrong ? 'Not yet. Change it and pause.' : opt('help') === 'test' ? 'There is a mistake here.' : opt('help') === 'hint' ? `Starts with "${R.target[0]}". ${R.m.why}` : R.m.why;
  if (N.view === 'retype' && R.shown) { nin.querySelector('.big').innerHTML = ctx + letters() + end; meter(); nin.querySelector('p').textContent = p; resizeNotch(); return; }
  show('retype', { width: 570, html: `<div class="card"><div class="txt"><div class="big">${ctx}${letters()}${end}</div>` + (R.ed ? '' : `<input type="text" id="rt" aria-label="Type the correct words" autocomplete="off" autocapitalize="off" spellcheck="false" placeholder="Type the correct words">`) + `<div class="track"><i></i></div><p>${esc(p)}</p></div><div class="row">${btn('restore', R.ed ? 'Undo' : 'Skip', 'esc')}</div></div>` });
  R.shown = true; meter();
  const i = $('rt'); if (i) { i.oninput = () => { R.typed = i.value; judge(); }; i.onpaste = e => { e.preventDefault(); toast('Paste is off while you practise'); }; if (!R.auto) i.focus(); }
}
// The line under the words fills, and the mark straightens from a wave into a tick.
function meter() { const t = R.typed, g = R.target; let n = 0; while (n < t.length && t[n] === g[n]) n++; const u = n / g.length, i = nin.querySelector('.track i'); if (i) { i.style.setProperty('--p', u); i.classList.toggle('bad', t.length > n); } glyph.set(t.length > n ? 'found' : 'write', u); }
function correct() {
  const r = R, g = r.m.group; R = null; clearTimeout(r.t);
  S.live.retyped++; if (!r.red) S.live.first++;
  S.streak = r.red ? 0 : S.streak + 1;
  if (r.ed) { const d = r.typed.length - r.orig.length, b = r.back >= r.s + r.orig.length ? r.back + d : r.back; r.ed.ta.setSelectionRange(b, b); r.ed.active = null; r.ed.scan(); }
  const tally = tallies[g] ||= [0, 0]; tally[1]++; if (!r.red) tally[0]++;
  const up = S.streak >= 5 && opt('help') !== 'test' ? (opt('help') === 'copy' ? 'hint' : 'test') : '';
  show('correct', { width: up ? 520 : 400, close: up ? 9000 : 2100, html: card(`<div class="big in">${esc(r.typed.trim())}</div><p>${esc(g)}: ${tally[0]} of ${tally[1]} right the first time</p>`, up ? btn('close', 'Stay here') + btn('up-' + up, `Try ${up === 'hint' ? 'Hint' : 'Test'}`, '', 'pri') : '') });
  setTimeout(fx.burst, 120);
}
function restore() {
  if (!R) return; const r = R; R = null; clearTimeout(r.t);
  if (r.ed) { r.ed.ta.value = r.ed.v.slice(0, r.s) + r.orig + r.ed.v.slice(r.ed.v.length - r.tail); r.ed.ta.setSelectionRange(r.back, r.back); r.ed.scan(); }
  quiet();
}
const tallies = { 'Missing "to"': [2, 4], 'Verb tense': [4, 6] };

// ---------- popup on an underline ----------
function popup(ed, m) {
  const p = $('pop'), u = ed.mir.querySelector(`u[data-i="${ed.marks.indexOf(m)}"]`); if (!u) return;
  const hold = stops(m, ed), r = u.getBoundingClientRect();
  p.innerHTML = `<b>${hold && opt('help') !== 'copy' ? 'Mistake' : esc(m.fix)}</b><p>${esc(m.why)}</p><div class="row">${hold ? '<button type="button" data-p="jump" class="pri">Retype it</button>' : '<button type="button" data-p="fix" class="pri">Fix</button>'}${m.type === 'typo' ? '<button type="button" data-p="dict">Add to dictionary</button>' : ''}<button type="button" data-p="no">Not a mistake</button></div>`;
  p.hidden = false; p.style.left = Math.max(12, Math.min(r.left, innerWidth - p.offsetWidth - 12)) + 'px'; p.style.top = Math.min(r.bottom + 8, innerHeight - p.offsetHeight - 120) + 'px';
  ed.chip.hidden = true;
  p.onclick = e => {
    const a = e.target.closest('button')?.dataset.p; if (!a) return; p.hidden = true; ed.active = m;
    if (a === 'jump') jump(ed); if (a === 'fix') { ed.activate(m); ed.accept(); ed.ta.focus(); }
    if (a === 'dict') { S.dict.unshift(m.bad.toLowerCase()); ed.active = null; eds.forEach(x => x.scan()); quiet(); }
    if (a === 'no') ed.ignore(m);
  };
}

// ---------- vocab ----------
const offeredWords = new Set;
function vocabTip(text, end) {
  const last = text.split(/[.!?\n]+/).filter(s => s.trim()).pop() || '';
  if (end) for (const v of S.vocab) if (last.toLowerCase().includes(v.w.toLowerCase())) v.uses++;
  const v = S.vocab.find(v => v.near && v.uses < 3 && !offeredWords.has(v.w) && new RegExp(v.near, 'i').test(last)); if (!v) return;
  offeredWords.add(v.w); show('tip', { width: 440, close: 6000, html: `<p>Try your word</p><div class="big in">${esc(v.w)}</div><p>${esc(v.eg)}</p>` }); return true;
}
function saveWord(text) {
  const t = (text ?? (cur ? cur.v.slice(cur.ta.selectionStart, cur.ta.selectionEnd) : '')).trim();
  if (!t) return show('found', { ear: 'Select a word first', close: 2500 });
  if (!S.vocab.some(v => v.w === t)) S.vocab.unshift({ w: t, mean: '', eg: '', near: '', uses: 0 });
  show('correct', { ear: 'Saved to vocab', close: 1800 }); drawWords();
}

// ---------- describe and write ----------
const W = { n: 0, idea: '', text: '', ed: null };
function openWrite(idea = '') {
  if (R) return; W.ed = cur && cur.app !== 'AI chat' ? cur : eds[0]; W.text = ''; W.n = 0;
  show('write', { width: 520, html: `<input type="text" id="idea" aria-label="Describe what to write" placeholder="Describe it in Vietnamese or English" autocomplete="off"><div class="row">${['xin nghỉ thứ 6, lịch sự, ngắn', 'báo đến trễ 15 phút', 'cảm ơn Anna đã giúp'].map(t => `<button type="button" data-idea="${t}">${t}</button>`).join('')}</div>` });
  const i = $('idea'); i.value = idea; if (!tour.on) i.focus();
}
function makeText() {
  const again = W.text; notch.classList.add('is-thinking'); glyph.set('think'); fx.thinking = true; document.body.dataset.mode = 'think';
  setTimeout(() => {
    if (N.view !== 'write') return; W.text = draft(W.idea, W.n);
    if (!W.text) { show('write', { width: 500, html: `<div class="big in">No model in this mock</div><p>The real app can write this. Here, only three ideas have an answer.</p><div class="row end">${btn('close', 'Close', 'esc')}${btn('write', 'Choose an idea', '', 'pri')}</div>` }); return; }
    show('write', { width: 540, html: `<div class="big in small" tabindex="-1" id="res">${esc(W.text)}</div><div class="row end">${btn('close', 'Close', 'esc')}${btn('again', 'Try again', 'R')}${btn('insert', 'Insert', 'tab', 'pri')}</div>` });
    if (!tour.on) $('res').focus();
  }, again ? 500 : 800);
}
function insertText() { const e = W.ed; if (!W.text) return; const c = e.ta.selectionStart, pre = e.v.slice(0, c), t = (pre && !/\s$/.test(pre) ? ' ' : '') + W.text; e.replace(c, e.ta.selectionEnd, t); e.ta.setSelectionRange(c + t.length, c + t.length); W.text = ''; e.scan(); show('correct', { ear: 'Inserted', close: 1300 }); if (!tour.on) e.ta.focus(); }

// ---------- masking ----------
const M = { map: {}, list: [] };
const TICK = 'M' + Mark.PTS.tick.filter((_, i) => i % 7 === 0).map(p => p.map(v => (v * .24).toFixed(2)).join(' ')).join('L'); // the tick of the logo
const SAMPLE = 'Write a short reply to Nguyễn Văn Mẫu. Email mau.nguyen@example.com, phone 0900 000 000, citizen ID 000000000000.';
function mask() {
  if (R) return; const ed = cur && !$('w-ai').classList.contains('on') ? cur : AI; W.ed = ed;
  if (ed === AI && !AI.v.trim() && Object.keys(M.map).length && $('ailog').textContent.includes('[')) return unmask();
  M.ed = ed; M.list = findPrivate(ed.v);
  if (!M.list.length) return show('found', { ear: 'Nothing to hide', close: 2500 });
  const uniq = M.list.filter((o, i, a) => a.findIndex(x => x.real === o.real) === i);
  const kind = { NAME: 'Name', EMAIL: 'Email', PHONE: 'Phone', ID: 'Citizen ID', CARD: 'Bank card', KEY: 'API key' };
  show('mask', { width: 570, html: card('<div class="big" id="mq"></div><p>Check it. Some data can be missed.</p>', btn('close', 'Cancel', 'esc') + btn('hide', 'Hide', '↩', 'pri'))
    + `<div class="mask">${uniq.map((o, i) => `<label style="--i:${i}"><input type="checkbox" id="hide-${i}" data-real="${esc(o.real)}" checked><svg viewBox="0 0 24 24" aria-hidden="true"><path class="off" d="M6 12H18"/><path class="on" pathLength="1" d="${TICK}"/></svg><span>${esc(o.real)}</span><small class="${o.sure ? '' : 'ask'}">${kind[o.kind]}${o.sure ? '' : ', not sure'}</small></label>`).join('')}</div>` });
  const list = nin.querySelector('.mask'); list.onchange = tally; tally(); resizeNotch();
  function tally() { const n = list.querySelectorAll('input:checked').length; $('mq').textContent = n ? `Hide ${n} ${n === 1 ? 'detail' : 'details'}?` : 'Nothing will be hidden'; nin.querySelector('[data-act=hide]').disabled = !n; }
}
function hideNow() {
  const on = new Set([...nin.querySelectorAll('input:checked')].map(i => i.dataset.real)); if (!on.size) return; let v = M.ed.v, n = 0;
  for (const o of [...M.list].reverse()) if (on.has(o.real)) { v = v.slice(0, o.s) + o.tag + v.slice(o.e); M.map[o.tag] = o.real; n++; }
  M.ed.set(v); show('correct', { ear: n + ' hidden', close: 1600 }); fx.burst();
}
function unmask() { for (const p of $('ailog').querySelectorAll('.them')) p.textContent = p.textContent.replace(/\[\w+_\d+\]/g, t => M.map[t] || t); const b = $('unmask'); if (b) b.remove(); show('correct', { ear: 'Real values back', close: 1800 }); }
function say(log, text, me) { const p = document.createElement('p'); p.className = me ? 'me' : 'them'; p.textContent = text; $(log).append(p); $(log).scrollTop = 1e6; return p; }
function sendAI() {
  const t = AI.v.trim(); if (!t) return; say('ailog', t, true); AI.set(''); const tag = k => (t.match(new RegExp(`\\[${k}_\\d+\\]`)) || [])[0];
  setTimeout(() => {
    const n = tag('NAME'), p = tag('PHONE');
    say('ailog', n || p ? `Dear ${n || 'customer'}, thank you for your message. We will call you at ${p || 'your number'} today.` : 'This is a mock chat. Write a message with a name or a phone number, then press Mask.');
    if (n || p) { const r = document.createElement('div'); r.className = 'row'; r.id = 'unmask'; r.innerHTML = '<button type="button">Unmask</button>'; r.firstChild.onclick = unmask; $('ailog').append(r); $('ailog').scrollTop = 1e6; }
  }, 700);
}

// ---------- chat ----------
function sendChat() {
  const t = CHAT.v.trim(); if (!t) return;
  clearTimeout(CHAT.t1); clearTimeout(CHAT.t2); clearTimeout(CHAT.t4);
  const list = CHAT.enabled() && opt('grammar') ? check(t, S.dict).filter(m => !CHAT.ign.has(CHAT.key(m))) : [];
  list.filter(m => !CHAT.known.has(CHAT.key(m)) && m.type === 'grammar').forEach(record);
  S.live.words += words(t); say('chatlog', t, true); CHAT.set('');
  const m = list.filter(x => stops(x, CHAT)).pop();
  if (!m) return list.length ? show('found', { ear: 'Sent with ' + list.length + (list.length > 1 ? ' typos' : ' typo'), close: 3000 }) : quiet();
  const from = Math.max(t.lastIndexOf('. ', m.s) + 2, t.lastIndexOf('! ', m.s) + 2, t.lastIndexOf('\n', m.s) + 1, 0), rest = t.slice(m.e).match(/^[^.!?\n]*[.!?]?/)[0];
  const h = opt('help'); pendingSent = { m, around: [from < 2 ? t.slice(0, m.s) : t.slice(from, m.s), rest] };
  show('practice', { width: 560, close: 9000, html: card(`<p>Sent. Type it right once?</p><div class="big in"><span class="dim">${esc(pendingSent.around[0])}</span>${h === 'copy' ? esc(m.fix) : '____'}<span class="dim">${esc(rest)}</span></div><p>${h === 'test' ? 'There is a mistake here.' : esc(m.why)}</p>`, btn('close', 'Later') + btn('retype', 'Retype', nice(S.keys.jump), 'pri')) });
}
let pendingSent = null;
function retypeSent() { if (!pendingSent) return; const { m, around } = pendingSent; pendingSent = null; R = { ed: null, m, orig: m.bad, target: m.fix, typed: '', red: false, around, auto: tour.on }; progress(); }

// ---------- menu ----------
function menu() {
  if (N.view === 'menu') return quiet(); if (R) return;
  const it = (a, l, k = '') => `<button type="button" data-act="${a}"><span>${l}</span>${k ? `<kbd>${nice(k)}</kbd>` : ''}</button>`;
  show('menu', { width: 330, html: `<div class="menu">${it('jump', 'Jump to the mistake', S.keys.jump)}${it('practice', opt('practice') ? 'Turn practice off' : 'Turn practice on', S.keys.practice)}${it('write', 'Describe and write', S.keys.write)}${it('mask', 'Mask or unmask', S.keys.mask)}${it('go-stats', 'Stats')}${it('go-words', 'Words')}${it('go-preferences', 'Settings')}${it('pause', paused() ? 'Resume' : 'Pause for 1 hour')}</div>` });
  if (!tour.on) nin.querySelector('button').focus();
}
function act(a) {
  if (a.startsWith('go-')) { quiet(); return go(a.slice(3), false); }
  if (a.startsWith('up-')) { S.streak = 0; put('help', a.slice(3)); return quiet(); }
  ({ jump: () => pendingSent && !$('w-mail').classList.contains('on') ? retypeSent() : jump(), later: () => { quiet(); }, close: () => { pendingSent = null; quiet(); }, restore, retype: retypeSent,
    practice: () => { put('practice', !opt('practice')); show('found', { ear: opt('practice') ? 'Practice on' : 'Practice off', close: 1800 }); }, write: () => openWrite(), mask, vocab: () => saveWord(), insert: insertText, again: () => { W.n++; makeText(); }, hide: hideNow,
    pause: () => { S.pausedUntil = paused() ? 0 : Date.now() + 36e5; eds.forEach(e => { e.active = null; e.scan(); }); quiet(); } })[a]?.();
}
nin.onclick = e => { const b = e.target.closest('button'); if (!b) return; if (b.dataset.idea) { W.idea = b.dataset.idea; $('idea').value = W.idea; return makeText(); } act(b.dataset.act); };
$('mark').onclick = $('mb-app').onclick = menu;

// ---------- stats ----------
const DATA = {
  week: { rate: 3.6, was: 4.4, label: 'last week', words: 1240, typo: [['teh', 'the', 9], ['recieve', 'receive', 4], ['wich', 'which', 3]], grammar: [['want discuss', 'want to discuss', 11, 'Missing "to"'], ['has went', 'went', 8, 'Verb tense'], ['a hour', 'an hour', 5, 'Articles']], phrase: [['forward to meet', 'forward to meeting', 4], ['depend of', 'depend on', 3], ['discuss about', 'discuss', 2]], done: [14, 11], line: [6.1, 5.8, 5.9, 5.2, 4.9, 4.7, 4.4, 3.6], x: 'last 8 weeks' },
  month: { rate: 4.4, was: 5.5, label: 'last month', words: 5310, typo: [['teh', 'the', 31], ['becuase', 'because', 17], ['recieve', 'receive', 12]], grammar: [['has went', 'went', 38, 'Verb tense'], ['want discuss', 'want to discuss', 35, 'Missing "to"'], ['informations', 'information', 14, 'Plurals']], phrase: [['depend of', 'depend on', 11], ['forward to meet', 'forward to meeting', 9], ['discuss about', 'discuss', 7]], done: [58, 41], line: [7.4, 7, 6.2, 5.8, 5.5, 4.4], x: 'last 6 months' },
  all: { rate: 5.6, was: 7.4, label: 'first month', words: 24800, typo: [['teh', 'the', 140], ['adn', 'and', 88], ['recieve', 'receive', 52]], grammar: [['has went', 'went', 171, 'Verb tense'], ['want discuss', 'want to discuss', 160, 'Missing "to"'], ['he go', 'he goes', 92, 'Verb agreement']], phrase: [['depend of', 'depend on', 47], ['forward to meet', 'forward to meeting', 39], ['discuss about', 'discuss', 33]], done: [240, 151], line: [7.4, 7, 6.2, 5.8, 5.5, 4.4], x: 'since the start' } };
const st = { view: 'week', open: '', wipe: false };
function record(m) { if (!S.history) return; const k = m.type === 'typo' ? 'typo' : m.phrase ? 'phrase' : 'grammar', o = S.live[k], id = m.bad.toLowerCase() + '|' + m.fix.toLowerCase() + '|' + m.group; o[id] = (o[id] || 0) + 1; S.live.log.push([id, Date.now(), cur?.app || '']); }
function drawStats() {
  const d = S.sample ? DATA[st.view] : null, L = S.live, lists = {}, liveN = L.log.length;
  for (const k of ['typo', 'grammar', 'phrase']) { const m = new Map((d?.[k] || []).map(([b, f, n, g]) => [b + '|' + f, { b, f, n, g }])); for (const [id, n] of Object.entries(L[k])) { const [b, f, g] = id.split('|'), key = b + '|' + f; m.has(key) ? m.get(key).n += n : m.set(key, { b, f, n, g }); } lists[k] = [...m.values()].sort((a, b) => b.n - a.n).slice(0, 4); }
  const top = `<div class="top"><div class="seg" role="group" aria-label="Period">${[['week', 'Week'], ['month', 'Month'], ['all', 'All time']].map(([k, l]) => `<button type="button" data-v="${k}" aria-pressed="${st.view === k}">${l}</button>`).join('')}</div><span class="note">${d ? 'Sample data, plus the mistakes you make in this mock' : 'Only what you typed in this mock'}</span></div>`;
  const total = (d?.words || 0) + L.words;
  if (!d && !liveN) { $('stats').innerHTML = top + `<div class="first" style="padding:50px 0"><h2>No mistakes recorded yet</h2><p>Write a few sentences in Mail. Your most common mistakes show up here.</p><button type="button" class="pri" data-s="write">Open Mail</button></div>`; return; }
  const rate = d ? ((d.rate * d.words / 100 + liveN) / total * 100) : liveN / Math.max(1, total) * 100;
  const max = Math.max(1, ...Object.values(lists).flat().map(r => r.n));
  const col = (t, k) => `<div><h3>${t}</h3>${lists[k].map(r => { const id = r.b + '|' + r.f; return `<button type="button" data-row="${esc(id)}" aria-expanded="${st.open === id}"><span>${r.g && k === 'grammar' ? esc(r.g) : esc(r.b) + ' → ' + esc(r.f)}</span><b>${r.n}</b><i style="--p:${Math.max(3, r.n / max * 100)}%"></i></button>`; }).join('') || '<p class="note">None yet.</p>'}</div>`;
  const row = Object.values(lists).flat().find(r => r.b + '|' + r.f === st.open);
  $('stats').innerHTML = top + `<div class="lead"><div><strong>${rate.toFixed(1)}</strong>mistakes per 100 words${d ? `<p class="note">${d.label}: ${d.was}. ${total.toLocaleString('en-US')} words checked.</p>` : `<p class="note">${total} words checked.</p>`}</div>${d ? `<div><h3>Are you making fewer mistakes? Per 100 words, ${d.x}</h3><svg id="chart" role="img" aria-label="Mistakes per 100 words fell from ${d.line[0]} to ${d.line.at(-1)}, ${d.x}"></svg></div>` : ''}</div>
  <div class="three">${col('Top typos', 'typo')}${col('Top grammar', 'grammar')}${col('Top phrases', 'phrase')}</div>
  ${row ? `<div class="detail"><div><b>${esc(row.b)} → ${esc(row.f)}</b><p class="note">${row.n} times. ${S.sentences ? 'Your next sentences with it will be saved here.' : 'Turn on Save sentences in Settings to keep the full sentence.'}</p></div><button type="button" class="pri" data-drill="${esc(row.b)}">Practice this</button></div>` : ''}
  <div class="foot"><span>Practice: ${(d?.done[0] || 0) + L.retyped} retyped, ${(d?.done[1] || 0) + L.first} right the first time</span>${st.wipe ? '<span><button type="button" data-s="wipe" class="pri">Delete everything</button> <button type="button" data-s="keep">Keep</button></span>' : '<button type="button" data-s="ask">Delete all history</button>'}</div>`;
  if (d) chart(d.line);
}
function chart(a) {
  const s = $('chart'); if (!s || !s.clientWidth) return; const w = s.clientWidth, h = s.clientHeight, hi = 8, x = i => 14 + i * (w - 44) / (a.length - 1), y = v => h - 14 - v / hi * (h - 30);
  const pts = a.map((v, i) => `${x(i)},${y(v)}`).join(' ');
  s.innerHTML = `<line x1="0" x2="${w}" y1="${y(0)}" y2="${y(0)}" stroke="var(--line)"/><polyline points="${pts}" fill="none" stroke="var(--blue)" stroke-width="2.5" stroke-linejoin="round"/>${a.map((v, i) => `<circle cx="${x(i)}" cy="${y(v)}" r="${i === a.length - 1 ? 5 : 3}" fill="var(--blue)"/><text x="${x(i)}" y="${y(v) - 10}" text-anchor="middle" font-size="13" fill="var(--ink)">${w > 340 || i === 0 || i === a.length - 1 ? v : ''}</text>`).join('')}`;
}
new ResizeObserver(() => S.sample && chart(DATA[st.view].line)).observe($('stats'));
const DRILL = { 'want discuss': 'I want discuss the plan with you.', 'has went': 'She has went home early.', 'a hour': 'The call takes a hour.', informations: 'Thank you for the informations.', 'he go': 'He go to the office on Monday.', 'forward to meet': 'I look forward to meet you.', 'depend of': 'It depends of the budget.', 'discuss about': 'Let us discuss about the plan.' };
$('stats').onclick = e => {
  const b = e.target.closest('button'); if (!b) return; const d = b.dataset;
  if (d.v) st.view = d.v; if (d.row) st.open = st.open === d.row ? '' : d.row;
  if (d.s === 'ask') st.wipe = true; if (d.s === 'keep') st.wipe = false; if (d.s === 'wipe') { S.sample = st.wipe = false; S.live = { typo: {}, grammar: {}, phrase: {}, words: 0, retyped: 0, first: 0, log: [] }; }
  if (d.s === 'write') return go('fix', false);
  if (d.drill) { go('practice', false); over = {}; if (!S.practice) S.practice = true; const t = DRILL[d.drill] || `We ${d.drill} it today.`; MAIL.set(t); return MAIL.think(true); }
  drawStats();
};

// ---------- words ----------
let wtab = 'vocab';
function drawWords() {
  const voc = wtab === 'vocab';
  $('words').innerHTML = `<div class="top"><div class="seg" role="group" aria-label="List"><button type="button" data-t="vocab" aria-pressed="${voc}">Vocab</button><button type="button" data-t="dict" aria-pressed="${!voc}">Dictionary</button></div><span class="note">${voc ? 'Words you want to use more' : 'Words that are never underlined'}</span></div>
  <form class="add">${voc ? '<input id="neww" aria-label="New word or phrase" placeholder="Word or phrase">' : '<textarea id="neww" rows="1" aria-label="New dictionary words" placeholder="One word per line"></textarea>'}<button class="pri">Add</button></form>
  ${voc ? S.vocab.map((v, i) => `<div class="item"><div><b>${esc(v.w)}</b><p>${v.mean ? esc(v.mean) + '. ' : ''}${v.eg ? esc(v.eg) : 'The app adds a meaning and an example.'}</p></div><span class="note">${v.uses >= 3 ? 'Learned' : `Used ${v.uses} of 3`}</span><button type="button" data-x="${i}" aria-label="Remove ${esc(v.w)}">Remove</button></div>`).join('') || '<p class="note">No saved words. Select a phrase in Mail and press ' + nice(S.keys.vocab) + '.</p>'
    : S.dict.map((w, i) => `<div class="item"><div><b>${esc(w)}</b></div><button type="button" data-x="${i}" aria-label="Remove ${esc(w)}">Remove</button></div>`).join('') || '<p class="note">Empty. Add a word here or from an underline.</p>'}
  ${voc ? '' : '<div class="foot"><span class="note">Import: paste a list above, one word per line.</span><button type="button" id="copyw">Copy list</button></div>'}`;
  $('words').querySelector('form').onsubmit = e => { e.preventDefault(); const l = $('neww').value.split('\n').map(s => s.trim()).filter(Boolean); if (!l.length) return; if (voc) l.forEach(w => S.vocab.unshift({ w, mean: '', eg: '', near: '', uses: 0 })); else S.dict = [...new Set([...l, ...S.dict])]; eds.forEach(x => x.scan()); drawWords(); $('neww').focus(); };
  const c = $('copyw'); if (c) c.onclick = () => navigator.clipboard.writeText(S.dict.join('\n')).then(() => c.textContent = 'Copied', () => c.textContent = 'Copy failed');
}
$('words').onclick = e => { const b = e.target.closest('button'); if (!b) return; if (b.dataset.t) { wtab = b.dataset.t; drawWords(); } if (b.dataset.x) { (wtab === 'vocab' ? S.vocab : S.dict).splice(+b.dataset.x, 1); eds.forEach(x => x.scan()); drawWords(); } };

// ---------- settings ----------
let page = 'Checking', rec = '';
const sw = (k, l, p = '') => `<label class="set"><span>${l}${p ? `<p>${p}</p>` : ''}</span><input class="sw" type="checkbox" role="switch" data-k="${k}" ${S[k] ? 'checked' : ''}></label>`;
const pick = (k, l, o, p = '', v = S[k]) => `<label class="set"><span>${l}${p ? `<p>${p}</p>` : ''}</span><select data-k="${k}">${o.map(([a, b]) => `<option value="${a}" ${a === v ? 'selected' : ''}>${b}</option>`).join('')}</select></label>`;
const HELP = { none: 'Stops you for every mistake.', 5.5: 'Verb tense, agreement and missing "to".', 6.5: 'Adds articles, prepositions and plurals.', 7.5: 'Adds phrasal verbs, collocations and word choice.' };
const PAGES = {
  Checking: () => sw('on', 'Check my writing') + sw('typos', 'Typos', 'Red underline') + sw('grammar', 'Grammar', 'Blue underline') + sw('next', 'Next word', S.practice ? 'Paused while practice mode is on.' : 'A grey guess. Tab accepts it.'),
  Practice: () => sw('practice', 'Practice mode', 'You retype the mistake. Tab does not fix it for you.') + pick('when', 'When to stop me', [['now', 'Right away'], ['end', 'End of sentence'], ['jump', 'When I press Jump']]) + pick('help', 'Help', [['copy', 'Copy: show the answer'], ['hint', 'Hint: first letter and rule'], ['test', 'Test: only say it is wrong']]) + pick('band', 'IELTS target', [['none', 'No target'], ['5.5', '5.5'], ['6.5', '6.5'], ['7.5', '7.5']], HELP[S.band] + ' A difficulty level, not a score.'),
  Apps: () => Object.entries(S.apps).map(([a, v]) => pick('app:' + a, a, [['on', 'On'], ['nopractice', 'Practice off'], ['off', 'Off']], '', v)).join('') + '<p class="note" style="margin-top:12px">Password fields are always off.</p>',
  Shortcuts: () => [['jump', 'Jump to the mistake'], ['practice', 'Practice on or off'], ['write', 'Describe and write'], ['vocab', 'Save to vocab'], ['mask', 'Mask or unmask']].map(([k, l]) => `<div class="set"><span>${l}${rec === k ? '<p>Press the new keys. Esc cancels.</p>' : ''}</span><button type="button" data-rec="${k}">${rec === k ? 'Waiting' : nice(S.keys[k])}</button></div>`).join('') + '<div class="set"><span>Accept a fix or next word</span><kbd>Tab</kbd></div><div class="set"><span>Ignore</span><kbd>Esc</kbd></div>',
  Look: () => pick('motion', 'Motion', [['full', 'Full motion'], ['less', 'Less motion']], 'Less motion stops the endless desktop and uses less battery.') + sw('login', 'Open at login'),
  Privacy: () => '<div class="set"><span>AI engine<p>Your text stays on this Mac. Your own cloud key comes in release 3.</p></span><b>Apple on-device</b></div>' + sw('history', 'Keep history', 'Wrong words, fixes, app and time. Never the full text.') + sw('sentences', 'Save sentences', 'Keeps your full sentences as examples.') + `<div class="set"><span>${paused() ? 'Paused for 1 hour' : 'Pause for 1 hour'}<p>Stops all reading.</p></span><button type="button" data-act="pause">${paused() ? 'Resume' : 'Pause'}</button></div>`,
};
function drawSet() { $('set').innerHTML = `<nav aria-label="Settings pages">${Object.keys(PAGES).map(p => `<button type="button" data-page="${p}" aria-current="${p === page}">${p}</button>`).join('')}</nav><div>${PAGES[page]()}</div>`; }
$('set').onclick = e => { const b = e.target.closest('button'); if (!b) return; if (b.dataset.page) { page = b.dataset.page; rec = ''; } if (b.dataset.rec) rec = b.dataset.rec; if (b.dataset.act) act(b.dataset.act); const f = b.dataset; drawSet(); $('set').querySelector(f.page ? `[data-page="${f.page}"]` : f.rec ? `[data-rec="${f.rec}"]` : '[data-act]')?.focus(); };
$('set').onchange = e => { const k = e.target.dataset.k, v = e.target.type === 'checkbox' ? e.target.checked : e.target.value; k.startsWith('app:') ? (S.apps[k.slice(4)] = v, apply()) : put(k, v); drawSet(); $('set').querySelector(`[data-k="${k}"]`)?.focus(); };
function apply() {
  const less = opt('motion') === 'less'; document.body.classList.toggle('calm', less); if (fx.calm !== less) fx.setCalm(less);
  eds.forEach(e => { e.scan(); e.guess(); }); if (['quiet', 'off'].includes(N.view)) quiet();
  $('mb-state').textContent = !opt('on') ? 'Checking off' : opt('practice') ? 'Practice on' + (opt('band') === 'none' ? '' : ', target ' + opt('band')) : 'Practice off';
}

// ---------- first run ----------
let fstep = 0;
function drawFirst() {
  const p = (l, s, k, v) => `<button type="button" data-k="${k}" data-v="${v}" aria-pressed="${String(S[k]) === v}">${l}<small>${s}</small></button>`;
  $('first').innerHTML = `<div class="first"><span id="fmark"></span>${[
    '<h2>Let Onceover read your text fields</h2><p>macOS will ask for Accessibility access. The app needs it to find mistakes and write the fix. Your text stays on this Mac.</p><button type="button" class="pri" data-n>Allow access</button>',
    `<h2>Which IELTS band do you want?</h2><div class="pick">${p('5.5', 'Tense, agreement, missing "to"', 'band', '5.5')}${p('6.5', 'Adds articles, prepositions, plurals', 'band', '6.5')}${p('7.5', 'Adds phrasal verbs and word choice', 'band', '7.5')}${p('No target', 'Stops you for everything', 'band', 'none')}</div><button type="button" class="pri" data-n>Continue</button>`,
    `<h2>Do you want to retype your mistakes?</h2><div class="pick">${p('Yes, practice mode', 'You type the correct words yourself', 'practice', 'true')}${p('No, let Tab fix them', 'Faster, but you learn less', 'practice', 'false')}</div><button type="button" class="pri" data-n>Start writing</button>`][fstep]}</div>`; new Mark($('fmark'), ['wave', 'rest', 'tick'][fstep], { width: 6 });
}
$('first').onclick = e => { const b = e.target.closest('button'); if (!b) return; if ('n' in b.dataset) { if (++fstep > 2) { fstep = 0; over = {}; go('free', false); return; } if (fstep === 1) fx.burst(); } else put(b.dataset.k, b.dataset.k === 'practice' ? b.dataset.v === 'true' : b.dataset.v); drawFirst(); };

// ---------- scenes and the endless tour ----------
const MAIL = new Ed($('ed-mail'), 'Mail', 'Message'), CHAT = new Ed($('ed-chat'), 'Team chat', 'Message to the team'), AI = new Ed($('ed-ai'), 'AI chat', 'Message to the AI'), eds = [MAIL, CHAT, AI];
const tour = { on: true, id: 0 };
const STOP = Symbol(), wait = (ms, id = tour.id) => new Promise((ok, no) => setTimeout(() => id === tour.id ? ok() : no(STOP), ms));
const cap = async k => { const e = $('keycap'); e.textContent = k; e.classList.add('on'); await wait(260); e.classList.add('hit'); await wait(150); e.classList.remove('hit'); setTimeout(() => e.classList.remove('on'), 420); };
const type = async (ed, text, ms = 58) => { ed.auto = true; cur = ed; for (const c of text) { const s = ed.ta.selectionStart, e = ed.ta.selectionEnd; ed.ta.value = ed.v.slice(0, s) + c + ed.v.slice(e); ed.ta.setSelectionRange(s + 1, s + 1); ed.input(c); ed.paint(); await wait(ms + Math.random() * 40); } };
const field = async (id, text, ms = 55) => { for (const c of text) { const i = $(id); if (!i) return; i.value += c; i.dispatchEvent(new Event('input')); await wait(ms + Math.random() * 30); } };
const SCENES = [
  { id: 'intro', name: 'Mở app', el: 'v-loop', say: 'Lần đầu mở: không có cửa sổ. App làm mờ chính desktop đang dùng rồi thả nét của nó vào giữa.', hand: 'Bấm Get started hoặc Skip intro: nét bay vào notch.', init() { MAIL.set('Hi Anna,\nThe report is almost ready. I will send it before Friday.'); $('chatlog').replaceChildren(); say('chatlog', 'Is the report ready?'); say('chatlog', 'Almost. One more day.', true); }, async play() { await wait(9000); await leaveIntro(); } },
  { id: 'loop', name: 'Vòng lặp', el: 'v-loop', say: 'Bụi gom thành câu sai, tự sửa, hoá thành nét logo, rồi tan ra. Không có điểm đầu, không có điểm cuối.', hand: 'Rê chuột vào chữ để đẩy hạt.', async play() { await wait(17000); } },
  { id: 'fix', name: 'Sửa bằng Tab', el: 'w-mail', set: { practice: false }, say: 'Sai chính tả gạch đỏ, sai ngữ pháp gạch xanh. Bấm Tab là sửa.', hand: 'Gõ thử: teh, recieve, I want discuss. Rồi bấm Tab. Xoá lùi ngay sau đó thì chữ cũ quay lại.', init() { MAIL.set('Hi Anna,\n'); }, async play() { await wait(700); await type(MAIL, 'Thank you for teh '); await wait(900); await cap('Tab'); MAIL.accept(); await wait(500); await type(MAIL, 'report. I want discuss it on Friday.'); await wait(1700); await cap('Tab'); MAIL.accept(); await wait(2200); } },
  { id: 'practice', name: 'Luyện viết', el: 'w-mail', set: { practice: true, help: 'copy', when: 'end', band: '6.5' }, say: 'Luyện viết: con trỏ nhảy về chỗ sai, gõ tới đâu, gạch lượn trên notch duỗi thành dấu tick tới đó.', hand: () => `Gõ câu "She has went home." rồi bấm ${nice(S.keys.jump)} hoặc nút Retype để gõ lại.`, init() { MAIL.set('Hi Anna,\n'); }, async play() { await wait(600); await type(MAIL, 'I look forward to meet you.'); await wait(2300); await cap(nice(S.keys.jump)); jump(MAIL); await wait(900); await type(MAIL, 'forward to me', 95); await type(MAIL, 'r', 420); if (R) { MAIL.ta.value = MAIL.v.slice(0, MAIL.ta.selectionStart - 1) + MAIL.v.slice(MAIL.ta.selectionStart); MAIL.ta.setSelectionRange(MAIL.v.length - R.tail, MAIL.v.length - R.tail); MAIL.input(); } await wait(300); await type(MAIL, 'eting', 95); await wait(3000); } },
  { id: 'sent', name: 'Sau khi gửi', el: 'w-chat', set: { practice: true, help: 'copy', band: '6.5' }, say: 'Trong chat, Enter không bao giờ bị chặn. Gửi rồi thì gõ lại câu đó ngay trong notch.', hand: 'Gõ một câu sai rồi bấm Enter.', init() { $('chatlog').replaceChildren(); say('chatlog', 'Is the report ready?'); CHAT.set(''); pendingSent = null; }, async play() { await wait(600); await type(CHAT, 'Yes, he need one more day'); await cap('Enter'); sendChat(); await wait(2100); await cap(nice(S.keys.jump)); retypeSent(); await wait(600); await field('rt', 'he needs', 120); await wait(3000); } },
  { id: 'next-word', name: 'Đoán chữ', el: 'w-mail', set: { practice: false, next: true }, say: 'Đoán chữ kế tiếp, mặc định tắt. Tab nhận cả cụm, Option Tab nhận một chữ.', hand: 'Gõ thử: Let me know if you, hoặc Could you please.', init() { MAIL.set('Hi Anna,\n'); }, async play() { await wait(600); await type(MAIL, 'Let me know if you'); await wait(1300); await cap('Tab'); MAIL.accept(); await wait(700); await type(MAIL, '. Thank you for'); await wait(1000); await cap('⌥ Tab'); MAIL.accept(true); await wait(700); await cap('Tab'); MAIL.accept(); await wait(2000); } },
  { id: 'write', name: 'Tả ý', el: 'w-mail', say: 'Tả ý bằng tiếng Việt, app viết tiếng Anh ngay tại con trỏ.', hand: () => `Bấm ${nice(S.keys.write)} hoặc bấm nét trên notch, chọn Describe and write.`, init() { MAIL.set(''); }, async play() { cur = MAIL; MAIL.auto = true; MAIL.paint(); await wait(600); await cap(nice(S.keys.write)); openWrite(); await wait(500); await field('idea', 'xin nghỉ thứ 6, lịch sự, ngắn', 60); W.idea = $('idea')?.value || ''; await cap('Enter'); makeText(); await wait(3200); await cap('Tab'); insertText(); await wait(2600); } },
  { id: 'mask', name: 'Che dữ liệu', el: 'w-ai', say: 'Che tên, số điện thoại, email trước khi dán vào AI. Nhận câu trả lời thì trả dữ liệu thật về.', hand: 'Bấm Mask, bỏ tick mục không muốn che, bấm Send rồi Unmask. Dữ liệu là đồ giả.', init() { $('ailog').replaceChildren(); M.map = {}; AI.set(SAMPLE); }, async play() { cur = AI; await wait(1300); await cap(nice(S.keys.mask)); mask(); await wait(2600); await cap('Enter'); hideNow(); await wait(1700); sendAI(); await wait(2700); await cap(nice(S.keys.mask)); unmask(); await wait(2600); } },
  { id: 'stats', name: 'Thống kê', el: 'w-stats', say: 'Sai gì nhiều nhất, có tiến bộ không. Bấm một dòng để luyện đúng lỗi đó.', hand: 'Bấm một dòng rồi bấm Practice this.', init() { st.open = ''; st.view = 'week'; st.wipe = false; drawStats(); }, async play() { await wait(3200); st.open = 'has went|went'; drawStats(); await wait(3600); } },
  { id: 'words', name: 'Từ vựng', el: 'w-words', say: 'Vocab là từ muốn dùng nhiều hơn. Dictionary là từ không bao giờ bị gạch.', hand: 'Thêm từ vào Dictionary rồi gõ thử trong Mail.', init() { wtab = 'vocab'; drawWords(); }, async play() { await wait(3000); wtab = 'dict'; drawWords(); await wait(2600); } },
  { id: 'preferences', name: 'Cài đặt', el: 'w-set', say: 'Mọi công tắc ở đây có tác dụng ngay trong mock.', hand: 'Đổi Help sang Test, hoặc đổi phím tắt, rồi quay lại màn Tự do.', init() { drawSet(); }, async play() { for (const p of ['Checking', 'Practice', 'Shortcuts']) { page = p; drawSet(); await wait(2200); } } },
  { id: 'first-run', name: 'Lần đầu mở', el: 'w-first', say: 'Lần đầu chỉ hỏi ba câu: quyền, band, có luyện hay không.', hand: 'Bấm qua ba bước.', init() { fstep = 0; drawFirst(); }, async play() { await wait(2400); fstep = 1; drawFirst(); await wait(2400); fstep = 2; drawFirst(); await wait(2400); } },
  { id: 'free', name: 'Tự do', el: 'w-mail', manual: true, hand: 'Gõ gì cũng được. Nó chạy theo đúng Cài đặt. Mock chỉ biết khoảng 40 lỗi hay gặp.', init() { if (!/\S/.test(MAIL.v.replace('Hi Anna,', ''))) MAIL.set('Hi Anna,\n'); } },
  { id: 'logo', name: 'Logo', el: 'w-logo', manual: true, hand: 'Bấm từng trạng thái để xem nét biến hình.', init: drawLogo },
  { id: 'sources', name: 'Nguồn', el: 'w-src', manual: true, hand: 'Các app tham khảo và skill đã dùng.' },
];
// ---------- logo ----------
let big;
function drawLogo() {
  const L = [['rest', 'Rest'], ['think', 'Checking'], ['found', 'Mistake'], ['write', 'Half retyped'], ['right', 'Correct']];
  $('logo').innerHTML = `<div class="stage"><span id="lbig"></span></div><div class="seg" role="group" aria-label="State">${L.map(([k, l]) => `<button type="button" data-l="${k}" aria-pressed="${k === 'rest'}">${l}</button>`).join('')}</div>
  <p class="why">One line. It starts as the wave under a mistake, goes once around while you type it again, and ends as a tick.</p><div class="tiles">${['ice', 'peach', 'mint', 'night'].map(c => `<span class="tile ${c}"></span>`).join('')}<span class="sizes"><span></span><span></span><span></span></span></div>`;
  big = new Mark($('lbig'), 'rest', { width: 5.5 }); $('logo').querySelectorAll('.tile').forEach(t => new Mark(t, 'rest', { width: 6 })); $('logo').querySelectorAll('.sizes span').forEach((t, i) => new Mark(t, 'rest', { width: [6, 7, 8.5][i] }));
}
$('logo').onclick = e => { const b = e.target.closest('[data-l]'); if (!b) return; big.set(b.dataset.l, .5); for (const x of b.parentElement.children) x.setAttribute('aria-pressed', x === b); };
async function leaveIntro() { await Intro.leave(); $('desk').classList.remove('behind'); show('correct', { ear: 'Ready', close: 1600 }); }
$('intro-go').onclick = $('intro-skip').onclick = async e => { const start = e.currentTarget.id === 'intro-go'; take(); await leaveIntro(); go(start ? 'first-run' : 'free', false); };
let scene = SCENES[0];
const caption = () => { $('say').textContent = tour.on && scene.say ? scene.say : typeof scene.hand === 'function' ? scene.hand() : scene.hand; $('auto').textContent = tour.on ? 'Dừng' : 'Tự chạy'; };
function go(id, auto = tour.on, fresh = true) {
  const s = SCENES.find(x => x.id === id) || SCENES[0]; tour.id++; tour.on = auto && !s.manual; scene = s;
  document.querySelectorAll('.win.on,.hero.on').forEach(e => e.id !== s.el && e.classList.remove('on')); $(s.el).classList.add('on');
  $('keycap').className = ''; $('pop').hidden = true; R = null; pendingSent = null; over = { ...s.set }; eds.forEach(e => { e.auto = false; clearTimeout(e.t1); clearTimeout(e.t2); clearTimeout(e.t4); });
  cur = s.el === 'w-chat' ? CHAT : s.el === 'w-ai' ? AI : MAIL;
  const intro = s.id === 'intro'; $('desk').classList.toggle('behind', intro); if (intro) { $('v-loop').classList.remove('on'); $('w-mail').classList.add('on'); $('w-chat').classList.add('on'); Intro.start(); } else Intro.stop();
  if (fresh) s.init?.(); fx.setHero(s.id === 'loop'); apply(); quiet(); caption();
  for (const b of $('scenes').children) if (b.dataset.id) { b.setAttribute('aria-current', b.dataset.id === s.id); if (b.dataset.id === s.id) { const n = $('scenes'); n.scrollTo({ left: b.offsetLeft - n.clientWidth / 2, behavior: reduced.matches ? 'auto' : 'smooth' }); } }
  if (location.hash.slice(1) !== s.id) history.replaceState(null, '', '#' + s.id);
  if (!tour.on && matchMedia('(hover: hover)').matches && s.id !== 'intro' && $(s.el).contains(cur.root)) { const id = tour.id; setTimeout(() => id === tour.id && ['quiet', 'off'].includes(N.view) && cur.ta.focus(), 90); }
  if (tour.on) { const my = tour.id; s.play().then(() => { const i = SCENES.indexOf(s), n = SCENES[(i + 1) % SCENES.length]; go(n.manual ? 'intro' : n.id, true); }).catch(e => { if (e !== STOP) throw e; if (my === tour.id) tour.on = false; }); }
}
// A real click or key hands the desktop to the person.
function take() { if (!tour.on) return; tour.on = false; tour.id++; $('keycap').className = ''; eds.forEach(e => { e.auto = false; e.paint(); }); if (R) R.auto = false; if (scene.id === 'loop') caption(); caption(); }
$('scenes').innerHTML = '<button type="button" id="auto">Dừng</button>' + SCENES.map(s => `<button type="button" data-id="${s.id}">${s.name}</button>`).join('');
$('scenes').onclick = e => { const b = e.target.closest('button'); if (!b) return; if (b.id === 'auto') return tour.on ? take() : go(scene.manual ? 'intro' : scene.id, true); go(b.dataset.id, true); };
addEventListener('pointerdown', e => { if (!e.isTrusted) return; if (!e.target.closest('#bar')) take(); if (!e.target.closest('#pop')) $('pop').hidden = true; if (N.view === 'menu' && !e.target.closest('#notch,#mb-app')) quiet(); }, true);
addEventListener('hashchange', () => { const h = location.hash.slice(1); if (h !== scene.id && SCENES.some(s => s.id === h)) go(h, true); });
document.querySelectorAll('.close').forEach(b => b.onclick = () => go('loop', false));

// drag a window by its title bar
document.querySelectorAll('.tb').forEach(tb => tb.onpointerdown = e => { if (e.target.closest('button')) return; const w = tb.parentElement, x0 = e.clientX - (w.dx || 0), y0 = e.clientY - (w.dy || 0); tb.setPointerCapture(e.pointerId); tb.onpointermove = m => { w.dx = Math.max(-innerWidth / 2 + 40, Math.min(innerWidth / 2 - 40, m.clientX - x0)); w.dy = Math.max(-120, Math.min(innerHeight / 2 - 60, m.clientY - y0)); w.style.setProperty('--dx', w.dx + 'px'); w.style.setProperty('--dy', w.dy + 'px'); }; tb.onpointerup = tb.onpointercancel = () => tb.onpointermove = null; });

// ---------- keys ----------
const combo = e => [e.ctrlKey && 'Ctrl', e.altKey && 'Alt', e.shiftKey && 'Shift', e.metaKey && 'Meta', e.code.replace(/^(Key|Digit)/, '')].filter(Boolean).join('+');
addEventListener('keydown', e => {
  if (e.isTrusted && !e.target.closest?.('#bar')) take();
  if (e.isComposing) return; const done = () => { e.preventDefault(); e.stopPropagation(); }, k = combo(e), field = e.target.tagName === 'TEXTAREA' ? eds.find(x => x.ta === e.target) : null;
  if (rec) { if (/^(Control|Alt|Shift|Meta)/.test(e.code)) return; done(); if (e.key !== 'Escape' && (e.ctrlKey || e.altKey || e.metaKey)) { const other = Object.keys(S.keys).find(x => x !== rec && S.keys[x] === k); if (other) { drawSet(); $('set').querySelector(`[data-rec="${rec}"]`).textContent = 'Already used'; return; } S.keys[rec] = k; } else if (e.key !== 'Escape') return; const r = rec; rec = ''; drawSet(); $('set').querySelector(`[data-rec="${r}"]`).focus(); return; }
  const cmd = Object.keys(S.keys).find(x => S.keys[x] === k); if (cmd) { done(); return act(cmd); }
  if (e.key === 'Escape') {
    if (!$('pop').hidden) { $('pop').hidden = true; return; }
    if (R) { done(); const ed = R.ed; restore(); (ed || CHAT).ta.focus(); return; }
    if (field?.ghost) { field.ghost = ''; return field.paint(); }
    if (['write', 'mask', 'menu'].includes(N.view)) { done(); quiet(); return cur?.ta.focus(); }
    if (N.view === 'practice') { done(); pendingSent = null; return quiet(); }
    if (field?.hint()) { done(); return field.ignore(); } return quiet();
  }
  if (N.view === 'write') {
    if (e.target.id === 'idea' && e.key === 'Enter') { done(); W.idea = e.target.value.trim(); if (W.idea) makeText(); return; }
    if (W.text && e.target.id !== 'idea') { if (e.key === 'Tab' && !e.shiftKey) { done(); return insertText(); } if (e.key.toLowerCase() === 'r' && !e.metaKey && !e.ctrlKey) { done(); return act('again'); } }
  }
  if (N.view === 'mask' && e.key === 'Enter' && !e.target.closest('#nin button')) { done(); return hideNow(); }
  if (!field) return;
  if (e.key === 'Tab' && !e.shiftKey && field.accept(e.altKey)) return done();
  if (e.key === 'Backspace' && field.undo) { const u = field.undo; field.undo = null; done(); field.replace(u.s, u.s + u.fix.length, u.old); field.ign.add(field.key(u.m)); field.scan(); return quiet(); }
  if (e.key === 'Enter' && !e.shiftKey && field === CHAT) { done(); return sendChat(); }
  if (e.key === 'Enter' && !e.shiftKey && field === AI) { done(); return sendAI(); }
}, true);
document.addEventListener('selectionchange', () => { const e = eds.find(x => x.ta === document.activeElement); if (!e) return; if (R?.ed === e && !e.auto && R.typed === '' && e.ta.selectionStart === e.ta.selectionEnd && (e.ta.selectionStart < R.s || e.ta.selectionStart > e.v.length - R.tail)) { R = null; e.scan(); quiet(); } if (e.ghost && e.ta.selectionStart !== e.v.length) { e.ghost = ''; e.paint(); } });
$('chat-send').onclick = sendChat; $('ai-send').onclick = sendAI; $('ai-mask').onclick = () => { cur = AI; mask(); };
addEventListener('resize', () => { resizeNotch(); eds.forEach(e => e.paint()); });
const tick = () => { $('clock').textContent = new Date().toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' }); if (S.pausedUntil && !paused()) { S.pausedUntil = 0; apply(); quiet(); } }; tick(); setInterval(tick, 10000);

// ---------- start ----------
globalThis.mock = { tallies, S, N, eds, go, take, tour, get R() { return R; } };
function start(d) {
  if (d?.S) { Object.assign(S, d.S); eds.forEach((e, i) => e.set(d.text?.[i] || '')); }
  const id = d?.scene || location.hash.slice(1) || 'intro';
  N.w = N.tw = base(); paintNotch();
  go(id, d ? d.auto : !reduced.matches, !(d && !d.auto));
}
const hot = globalThis.claude?.hot;
hot?.snapshot?.(() => ({ S, text: eds.map(e => e.v), scene: scene.id, auto: tour.on }));
hot?.ready ? hot.ready(start) : start(hot?.data);
}
