# macOS commercial and freeware products for system-wide typing correction (checked 28 December 2026)

Evidence labels: **[V]** = vendor claim. **[I]** = independent source (a reviewer, a store listing, or Apple/press on another party). **[C]** = a competitor's claim about a product. No product was installed or run. Most pages were read through an extraction tool, so check exact wording before quoting.

Modes: A = automatic rewrite, no keypress. B = live underline or popup, user accepts. C = hotkey or selection. D = ghost-text autocomplete. E = dictation.

## Which products truly do Mode A (automatic, no keypress) across all apps?

### Takeaway
Six closed products and macOS itself claim automatic replacement. None covers every app, and no hands-on independent test of any of them was found. Charm is the only one found that claims automatic grammar as well as spelling; it is English only. For Vietnamese, Layouto is the only one that lists it as a main language, and its engine is a dictionary, not an AI model.

### Cited Findings

| Product | Trigger | What it fixes | Gaps | Languages | Local / cloud | Price | Alive evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Charm | While typing; grammar at punctuation | Spelling + grammar (+ D with Tab) | Google Docs, passwords, terminals; code editors start in Manual | English UK/US only | Local | $19.99 once | Blog updated Nov 2026 |
| Typo (typoapp.ai) | End of word (space) | Spelling/typos | Passwords, password managers, terminals, code editors | 11 full; Vietnamese only a small experimental pack | Local | Free tier; EUR 5.90/mo or 49/yr | v0.22 measured Nov 2026 |
| Layouto | Each word | Dictionary typos + wrong keyboard layout + snippets | User exception list | Autocorrect "over 20"; Vietnamese in Tier 1 | Local | $2.99/mo or $19.99/yr | v1.1, 31 Aug 2026 |
| Caramba Switcher Pro | While typing | Mainly wrong layout; also typos, capitals | Not found | English, Russian + 3 listed | Not found | $6.99/yr | v2026.12.17 |
| Untypo | On Return, before the message is sent | Typos; optional AI tone rewrite | Passwords; text not ended with Return | Italian, English, German, French, Spanish | Local dictionary + cloud AI or own key | EUR 39 once (own key) or subscription; Setapp | v1.0.1 on Setapp |
| Typesfast | "Instant autocorrect" | Not found | Passwords, financial forms | Not found | Not found | Not found | Early-access page only |
| macOS autocorrect | While typing | Spelling | "Many macOS apps", not all | Many | Not stated | Free | macOS 27 |

**Charm (Theodore HQ)**
- [V] Auto is the default mode; Manual uses Option-Command-V. Spells, Polish (grammar) and Oracle (prediction) can be switched per app. Has a personal dictionary and custom replacements. Two bundled models (Gemma 2 2B, Qwen3 4B); no third-party models. UK/US English only, with an option to leave other listed languages alone. Apple Silicon, macOS 14+. 14-day refund, no free tier — [Charm](https://www.theodorehq.com/charm)
- [V] Browsers and web apps work as you type from version 1.0.72; some online document editors need Manual — [Charm](https://www.theodorehq.com/charm)
- [V] Skips password fields, leaves terminals alone, does not support Google Docs; VS Code starts in Manual — [Charm blog](https://www.theodorehq.com/charm/blog/best-autocorrect-for-mac)
- [V] Grammar fixes trigger at punctuation; the author asked for reports of wrong corrections. Launched on Hacker News May 2026 with 3 points and 1 comment — [Hacker News](https://news.ycombinator.com/item?id=48236589)
- [C] A competitor's comparison agrees on local processing, US/UK English and $19.99 — [DEV, by the maker of Brisktype](https://dev.to/jack_reacherrr/offline-grammar-checkers-for-mac-in-2026-what-actually-runs-on-your-mac-ld2)
- Conflict: a search extract of Charm marketing pages said browsers and Electron apps need the shortcut; the product page says browsers and web apps are automatic since 1.0.72. Native Electron coverage (Slack, Discord) is therefore the first thing to test in the refund window.

**Typo (typoapp.ai)**
- [V] Corrects when a word is finished; Backspace right after a fix restores the original. Custom words, dictionary import, per-language switches. macOS 12+, Apple Silicon and Intel; also Windows. Free: 500 fixes in the first month plus a 14-day unlimited trial — [Typo](https://typoapp.ai/en/)
- [V] Vietnamese is only an optional, experimental starter pack — [Typo](https://typoapp.ai/en/)
- Do not confuse it with the open source app of the same name: [killian-dunne/typo](https://github.com/killian-dunne/typo).

**Layouto**
- [V] Checks each word against the macOS spell checker and fixes it before the next word. Double Shift undoes; three undos of a word stop it. Exception Apps and My Words lists. macOS 13+, Mac App Store only — [Layouto](https://layouto.app/)
- [V] Vietnamese is in its automatic Tier 1 layout list; autocorrect covers "over 20 languages". The page as read does not name Vietnamese specifically for autocorrect — [Layouto](https://layouto.app/)

**Caramba Switcher Pro**
- [I, store listing] "Fixes typos on the fly", automatic layout switching, word exceptions, annual $6.99, updated 17 December 2026. Too few ratings for a score; user reviews are mixed — [Mac App Store](https://apps.apple.com/us/app/caramba-switcher-autocorrect/id1565826179?mt=12)

**Untypo**
- [V] Intercepts Return, corrects, then sends. Option-Z restores and saves an exception. Own keys for OpenAI, Claude, Gemini, Groq, or Ollama offline. Cloud price is inconsistent on its own page (EUR 19/yr versus 3.99/mo or 39.99/yr) — [Untypo](https://untypo.app/)
- [I] Setapp rating is 57% from 7 ratings; one reviewer says French works badly — [Setapp](https://setapp.com/apps/untypo)
- Mode note: no extra shortcut, but the fix happens on Return, not during typing. It is a borderline A.

**Typesfast**
- [V] "Instant autocorrect in every text field on your Mac"; "Be among the first to try it". Treat as pre-release — [Typesfast](https://typesfast.ai/)

**macOS built-in autocorrect**
- [V] Corrects misspelled words as you type in "many macOS apps"; can be switched off per app — [Apple Support, macOS 27](https://support.apple.com/guide/mac-help/typing-suggestions-correct-mistakes-mac-mchlp2299/mac)
- [C] Charm says it only works in fields that use Apple's text framework — [Charm blog](https://www.theodorehq.com/charm/blog/automatic-spelling-correction-every-app-mac)

**Text expanders used as autocorrect (A, but only for known strings)**
- Typinator: [V] "Fix your text as you type", system-wide; page updated 17 December 2026 — [Ergonis](https://ergonis.com/typinator). [I] $49.99 once for Mac or $29.99/yr with iOS, June 2026 — [TidBITS](https://tidbits.com/watchlist/typinator-10-1/)
- TextExpander: [I] a free tier was added October 2026 — [9to5Mac](https://9to5mac.com/2026/10/08/you-can-now-use-textexpander-for-free-across-mac-iphone-ipad-and-more/). Current autocorrect feature: not found.

**Wrong-layout fixers (related, not spelling)**
- Unfumble: automatic, 14 languages, no Vietnamese, $14.99 once — [Unfumble](https://unfumble.app/)
- Boomkey: automatic mode in beta — [Boomkey](https://boomkey.pro/compare)

**Source-visible leads for the open source researcher**
- [Backspace Bro](https://github.com/chansty/backspace-bro), [killian-dunne/typo](https://github.com/killian-dunne/typo), [keymend](https://github.com/garoknows/keymend), [typofix](https://github.com/4d1t-Codezz/typofix), [typefix](https://github.com/Alexanderhnj/typefix), [LocalAutocorrect](https://github.com/theregular/LocalAutocorrect)

### Inferences
- "Every app" is marketing. The repeated gaps are Google Docs, terminals, code editors and secure fields.
- The Mode A group is young and little reviewed; the established brands stay in Mode B or C.
- No closed Mode A product was found that combines automatic correction, an AI model, Vietnamese and free-form custom instructions.

### Gaps
- No independent accuracy, false-correction or latency test for any Mode A product.
- How these apps interact with Vietnamese Telex/VNI input methods: not found. It is a real risk, because both change text behind the cursor.
- Typesfast price, languages, processing location and release status: not found.

## Which products do Mode B (live detection, user accepts)?

### Takeaway
This is the mainstream "like Grammarly" group. The largest change in 2026 is that macOS 27 now does it for free, system-wide.

### Cited Findings

**Apple Intelligence proofreading, macOS 27**
- [V] "Automatically checks your grammar and spelling and offers suggestions virtually anywhere you type" — [Apple](https://www.apple.com/apple-intelligence/)
- [I] Blue underlines appear under errors and the user steps through them; they can take a few seconds on an M1 Max — [MacStories](https://www.macstories.net/stories/macos-27-the-macstories-review/9/)
- [V] Automatic proofreading is listed for Mac; Apple Intelligence supports Vietnamese, but the page does not say which languages proofreading covers — [Apple Support, 14 Dec 2026](https://support.apple.com/en-us/121115), [language list](https://support.apple.com/guide/mac-help/typing-suggestions-correct-mistakes-mac-mchlp2299/mac)
- Free. Custom instructions or per-app rules for proofreading: not found.

**Grammarly for Mac** (parent company reported renamed Superhuman in October 2025; product name kept)
- [C] Underlines and waits for acceptance; text goes to its servers; no automatic fixing — [Charm blog](https://www.theodorehq.com/charm/blog/best-autocorrect-for-mac)
- [V] Can be turned off per app; the Mac page names Word, Outlook, Apple Mail, Pages, Google Docs — [Grammarly](https://www.grammarly.com/desktop/mac)
- [V, search extract; page itself needs login] Unsupported: apps on Electron 11 or older and Mac App Store apps; examples VS Code, Evernote, OneNote, Telegram 9.0.1+, Trello, Google Chat — [Grammarly Support](https://support.grammarly.com/hc/en-us/articles/4428282986893-Grammarly-for-Mac-doesn-t-work-in-certain-apps-for-Mac)
- [V] Free; Pro $12/mo as displayed; tone adjustment and one style guide in Pro — [Plans](https://www.grammarly.com/plans)
- [I] A roundup reports 18 of the 20 latest US Mac App Store reviews gave one or two stars, for crashes and memory use — [macaiapps](https://www.macaiapps.com/blog/best-ai-writing-assistants-for-macos/)

**Refine**
- [V] Local by default, optional own key. Accessibility-based: Mail, Messages, Safari, Chrome, Word, Slack, Notion, Obsidian, VS Code, Xcode. Other apps need its Floating Editor. 38 languages (Vietnamese not confirmed). Grammar checks free; other features $38 once. macOS 14+ — [Refine](https://refine.sh/)
- [V] Suggestions as you type, page checked 18 December 2026. Exact accept step not described, so B is an inference — [Refine guide](https://refine.sh/guides/apple-writing-tools-alternatives)

**LanguageTool for Mac**
- [V] Underlines and cards in Mail, Messages, Notes, with Word, Slack and Teams in beta; a shortcut elsewhere. 30+ languages, dictionary, per-rule switches, style guide — [LanguageTool](https://languagetool.org/mac-desktop)
- [C] Premium about $60/yr; cloud unless self-hosted — [Charm blog](https://www.theodorehq.com/charm/blog/best-autocorrect-for-mac)

**ProWritingAid Desktop Everywhere**
- [V] Mac list includes Slack, Discord, Mail, Notes, Word, Pages, Scrivener, WhatsApp; Obsidian is partial. Updated 15 December 2026 — [Help Center](https://help.prowritingaid.com/article/201-compatible-apps-websites-prowritingaid)
- [I] About $120/yr — [aistackpicks](https://aistackpicks.com/reviews/prowritingaid-desktop-app-2026/). Mode B is an inference from the product type.

**Antidote 12 / Antidote+**
- [V] English and French only; installs on Mac; Personal $45 for the first year; also a perpetual licence — [Antidote store](https://www.antidote.info/en/buy). Works through integrations, not every app; its current app list was not found, only the [older Antidote 10 list](https://www.antidote.info/en/antidote-10/compatibility/mac).

**Grambo**
- [C] Offline by default, 90+ languages, subscription or lifetime — [DEV](https://dev.to/jack_reacherrr/offline-grammar-checkers-for-mac-in-2026-what-actually-runs-on-your-mac-ld2). Mode, price and Vietnamese: not found.

### Inferences
- A user on macOS 27 with Apple Silicon should try Apple's proofreading first; paid Mode B tools must now beat a free default.

### Gaps
- No official list of apps where Apple's automatic proofreading fails.
- Grammarly's own statement on whether any automatic correction exists on Mac: not found.

## Which products do Mode C (hotkey or selection)?

### Takeaway
This group has the best customization (own prompts, own keys, model choice) but needs a user action each time.

### Cited Findings

| Product | Customization | Models | Price | Source |
| --- | --- | --- | --- | --- |
| RewriteBar | Custom commands with shortcuts, personal context | 38 providers, own key, Ollama, LM Studio, Apple | $29 once (1 Mac), $59 (3) | [V](https://rewritebar.com/) |
| Kerlig | Custom actions, tone, presets | 350+ models, own key, local | $49 once (1 Mac), $79 (2); Setapp | [V](https://www.kerlig.com/) |
| WunderType | Unlimited prompts, one hotkey each | On-device, Ollama, OpenAI, OpenRouter | $8.99 once | [V](https://wundertype.com/) |
| microFix | Dictionary, replacement rules; no selection needed; any language claimed, Terminal claimed | Vendor cloud | $24 or $48/yr | [V](https://microai.jp/microfix) |
| TextFix | Tone note, dyslexia preset | Own key: Claude, Gemini, OpenAI | $9 once, 30 free fixes | [V](https://textfix.jonathanhind.com/) |
| Fixkey | Custom prompts, shortcuts; also voice | Not named | About $48/yr per a [directory](https://www.gappsy.com/tools/fixkey/) | [V](https://www.fixkey.ai/) |
| Brisktype | Snippets, app exclusions; also D | On-device | $39 once or $4.99/mo | [V](https://brisktype.com/) |
| Erratly | Any shortcut, review or auto-apply | Local, or own key | Not found | [V](https://erratly.slocaly.dev/) |
| GrammarFix | Not found; Vietnamese listed (search extract) | Not found | $1.99 once | [V](https://grammarfixai.app/) |
| Tidy | Not found | Apple on-device model, macOS 26+ | Free | [Product Hunt](https://www.producthunt.com/products/tidy-6) |
| GlideType | Not found | Not found | Waitlist, in development | [V](https://glidetype.com/en/) |
| BoltAI | AI Command and AI Inline | Own key | Sources conflict | [V](https://boltai.com/pricing) |
| Elephas | Not on pricing page | Own key, local | $19/mo or $180/yr | [V](https://elephas.app/pricing) |
| PopClip + AI extensions | Extensions | Own key | Amount not found; Setapp | [V](https://www.popclip.app/buy) |
| Raycast AI | AI commands | Many | AI needs paid Pro, about $8/mo yearly (search extract) | [I](https://dev.to/jeff_feldman_7ab3898/ai-writing-tools-for-mac-in-2026-compared-9-apps-and-the-one-job-each-is-actually-good-at-347) |

- WunderType conflict: a search extract described a Tab-to-accept suggestion mode, but the product page lists Tab autocomplete only as "Considering" — [WunderType](https://wundertype.com/)
- [I] Setapp shows Kerlig at 88% from 26 ratings, and PopClip at 98% from 1,371 — [macaiapps](https://www.macaiapps.com/blog/best-ai-writing-assistants-for-macos/)

### Inferences
- microFix is the closest C product to "just type": one key fixes the last text with no selection.

### Gaps
- Release dates for most small apps: not found. No C product was confirmed to have per-app rules.

## Which related products do Mode D (autocomplete) or E (dictation)?

### Takeaway
Cotypist is the only D product here with confirmed typo fixing, and the only product found with per-app custom instructions; each fix still needs Tab.

### Cited Findings
- **Cotypist (D + B)**: [V] flags a typo in the current word and Tab applies the fix; local; Apple Silicon, macOS 14+; best in English, many other languages — [Cotypist](https://cotypist.app/)
- [V] Full typo fixing starts at Plus ($6/mo billed yearly); Pro ($9/mo) adds per-app instructions and settings; Free only shows a typo indicator — [Pricing](https://cotypist.app/pricing), currency per [macaiapps](https://www.macaiapps.com/blog/best-ai-writing-assistants-for-macos/)
- [V] Slack partial; Google Docs needs Accessibility mode; not supported: Ghostty, Warp, Kitty, Zed, Sublime Text, OneNote, Thunderbird — [Compatibility](https://cotypist.app/compatibility)
- **Typeahead**: local autocomplete, 2.0 in July 2026, reported about $79 once — [Product Hunt](https://www.producthunt.com/products/typeahead)
- **Caret**: Tab completion — [Product Hunt](https://www.producthunt.com/products/caret-5)
- **MacAutocomplete**: listed at $125 lifetime — [vendor](https://macautocomplete.com/). **TypeSeer**: Mac and Windows — [vendor](https://typeseer.com/)
- **Wispr Flow (E)**: about $12/mo yearly, free tier. **Superwhisper (E)**: about $8.49/mo, local — [getvoibe, a competitor](https://www.getvoibe.com/resources/dictation-app-pricing/)

### Inferences
- Autocomplete reduces typing; it does not repair finished text. It complements Mode A.

### Gaps
- Vietnamese quality for D and E products: not found.
- Typo correction in Typeahead and Caret: not found.
