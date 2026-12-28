// Text rules used by the mock. Pure functions, no page access.
{
const VN = /[ăâđêôơưàảãáạằẳẵắặầẩẫấậèẻẽéẹềểễếệìỉĩíịòỏõóọồổỗốộờởỡớợùủũúụừửữứựỳỷỹýỵ]/i;
const TYPOS = { teh:'the', adn:'and', recieve:'receive', recieved:'received', tomorow:'tomorrow', tommorow:'tomorrow', definately:'definitely', seperate:'separate', wich:'which', becuase:'because', thier:'their', freind:'friend', occured:'occurred', untill:'until', beleive:'believe', wierd:'weird', goverment:'government', enviroment:'environment', alot:'a lot', dont:"don't", cant:"can't", didnt:"didn't" };
const PAST = { go:'went', send:'sent', see:'saw', meet:'met', have:'had', make:'made', write:'wrote', finish:'finished', call:'called', get:'got', buy:'bought', forget:'forgot' };
const BASE = { went:'go', saw:'see', sent:'send', met:'meet', had:'have', made:'make', wrote:'write', got:'get', forgot:'forget', finished:'finish', received:'receive' };
const S3 = { go:'goes', need:'needs', want:'wants', have:'has', like:'likes', work:'works', know:'knows', say:'says', make:'makes', send:'sends' };
const ING = { meet:'meeting', hear:'hearing', see:'seeing', work:'working', receive:'receiving', talk:'talking', discuss:'discussing' };
const V = 'discuss|ask|go|meet|see|talk|send|know|make|check|change|finish|join|improve|write|learn|call|work|say|get';
// [pattern, fix, group, band, reason]
const GRAMMAR = [
  [/\b(?:has|have) went\b/i, 'went', 'Verb tense', 5.5, 'Use "went" alone for the past'],
  [new RegExp(`\\b(want|need|plan|decide|hope)(s?) (${V})\\b`, 'i'), m => `${m[1]}${m[2]} to ${m[3]}`, 'Missing "to"', 5.5, m => `"${m[1]}${m[2]}" needs "to" before a verb`],
  [/\b(didn't|did not) (went|saw|sent|met|had|made|wrote|got|forgot|finished|received)\b/i, m => `${m[1]} ${BASE[m[2].toLowerCase()]}`, 'Verb tense', 5.5, 'After "did not", use the base verb'],
  [/(?<=\bI )(go|send|see|meet|have|make|write|finish|call|get|buy|forget)\b(?=[^.!?\n]*\b(?:yesterday|last (?:week|night|month|year))\b)/, m => PAST[m[1]], 'Verb tense', 5.5, 'It is finished, so use the past'],
  [/\b(he|she|it) (go|need|want|have|like|work|know|say|make|send)\b/i, m => `${m[1]} ${S3[m[2].toLowerCase()]}`, 'Verb agreement', 5.5, m => `With "${m[1].toLowerCase()}", the verb ends in "s"`],
  [/\bam agree\b/i, 'agree', 'Verb agreement', 5.5, '"Agree" is already a verb'],
  [/\b(they|we|you) was\b/i, m => `${m[1]} were`, 'Verb agreement', 5.5, m => `Use "were" with "${m[1].toLowerCase()}"`],
  [/\ba (hour|idea|email|update|example|issue|answer|error|apple|office)\b/i, m => `an ${m[1]}`, 'Articles', 6.5, 'Use "an" before a vowel sound'],
  [/\b(informations|advices|feedbacks|equipments|furnitures)\b/i, m => m[1].slice(0, -1), 'Plurals', 6.5, 'This noun has no plural'],
  [/\bmore (better|easier|faster|bigger|cheaper)\b/i, m => m[1], 'Word choice', 6.5, m => `"${m[1]}" already means more`],
  [/\bdepend(s?) of\b/i, m => `depend${m[1]} on`, 'Prepositions', 6.5, 'We say "depend on"', 1],
  [/\b(interested) (on|about)\b/i, 'interested in', 'Prepositions', 6.5, 'We say "interested in"', 1],
  [/\bdiscuss about\b/i, 'discuss', 'Phrasal verbs', 7.5, '"Discuss" takes no "about"', 1],
  [/\bforward to (meet|hear|see|work|receive|talk|discuss)\b/i, m => `forward to ${ING[m[1].toLowerCase()]}`, 'Phrasal verbs', 6.5, 'After "look forward to", use the ‑ing form', 1],
  [/\bmake (a )?research\b/i, 'do research', 'Collocations', 7.5, 'We "do" research', 1],
  [/(?<![\w'])i(?=\s|')/, 'I', 'Capital letters', 5.5, '"I" is always a capital letter'],
];
const same = (a, b) => /^[A-Z]/.test(a) ? b[0].toUpperCase() + b.slice(1) : b;

// Every mistake in the text, left to right, without overlaps.
function check(text, dict = []) {
  const out = [], skip = new Set(dict.map(w => w.toLowerCase()));
  // A part with Vietnamese letters is left alone.
  for (const part of text.matchAll(/[^,.!?\n]+[,.!?\n]?/g)) {
    if (VN.test(part[0])) continue;
    const add = (m, fix, x) => {
      const s = part.index + m.index, e = s + m[0].length;
      if (!out.some(o => s < o.e && e > o.s)) out.push({ s, e, bad: m[0], fix: same(m[0], fix), ...x });
    };
    for (const [re, fix, group, band, why, phrase] of GRAMMAR)
      for (const m of part[0].matchAll(new RegExp(re.source, re.flags + 'g')))
        add(m, typeof fix === 'function' ? fix(m) : fix, { type: 'grammar', group, band, phrase: !!phrase, why: typeof why === 'function' ? why(m) : why });
    for (const m of part[0].matchAll(/[A-Za-z']+/g)) {
      const w = m[0].toLowerCase();
      if (Object.hasOwn(TYPOS, w) && !skip.has(w)) add(m, TYPOS[w], { type: 'typo', group: 'Typo', band: 0, why: 'Spelling' });
    }
  }
  return out.sort((a, b) => a.s - b.s);
}

const GHOST = [[/let me know if you$/i, 'have any questions'], [/look forward to$/i, 'hearing from you'], [/thank you for$/i, 'your quick reply'], [/could you please$/i, 'send me the file'], [/i am writing to$/i, 'ask about the report'], [/please find$/i, 'the report attached'], [/see you$/i, 'next week']];
function nextWords(text) {
  const t = text.trimEnd(), g = GHOST.find(([re]) => re.test(t));
  return g ? (t === text ? ' ' : '') + g[1] : '';
}

const DRAFTS = [
  [/nghỉ|day off|leave/i, ["Hi Anna, could I take this Friday off? I'll finish the report before then.", "Hi Anna, I'd like to take Friday off. The report will be ready on Thursday."]],
  [/trễ|muộn|late/i, ["Hi Anna, I'm running about 15 minutes late. Please start without me.", "Sorry, I'll be 15 minutes late. I'll catch up from the notes."]],
  [/cảm ơn|thank/i, ["Hi Anna, thank you for your help this week. It made a big difference.", "Thanks for your help this week, Anna. I really appreciate it."]],
];
const draft = (idea, n) => { const d = DRAFTS.find(([re]) => re.test(idea)); return d && d[1][n % d[1].length]; };

const PII = [['EMAIL', /[\w.+-]+@[\w-]+\.[\w.]+\w/g], ['KEY', /\bsk-[\w-]{8,}/g], ['CARD', /\b(?:\d{4}[ -]?){3}\d{4}\b/g], ['ID', /\b\d{12}\b/g], ['PHONE', /(?:\+84|\b0)\d{2,3}[ .]?\d{3}[ .]?\d{3,4}\b/g], ['NAME', /\p{Lu}\p{Ll}+(?: \p{Lu}\p{Ll}+){1,3}/gu]];
function findPrivate(text) {
  const out = [], n = {};
  for (const [kind, re] of PII) for (const m of text.matchAll(re)) {
    if (kind === 'NAME' && !VN.test(m[0])) continue;
    if (out.some(o => m.index < o.e && m.index + m[0].length > o.s)) continue;
    out.push({ kind, s: m.index, e: m.index + m[0].length, real: m[0], sure: kind !== 'NAME' });
  }
  out.sort((a, b) => a.s - b.s);
  const seen = {};
  for (const o of out) o.tag = seen[o.real] ||= `[${o.kind}_${n[o.kind] = (n[o.kind] || 0) + 1}]`;
  return out;
}
globalThis.Engine = { check, nextWords, draft, findPrivate };
}
