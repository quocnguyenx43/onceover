# Open source projects for system-wide typing correction

Star counts, licenses and dates come from the GitHub API, read on 2026-12-28, about 18:45 to 18:55 UTC+7 (11:45 to 11:55 UTC). Each repository link is the source for its table row. No project was installed or run: "confirmed" means confirmed in source code, not in use. Speed and accuracy numbers are the authors' own claims.

Modes: A automatic, B live underline or popup, C hotkey or trigger, D ghost text, E building block. Evidence: S = source read, R = README read, "description" = only the GitHub description was read, "meta" = API metadata only.

## Which repositories exist?

### Takeaway
The field is crowded but very young. Popular tools use mode B, C or D. The projects that do mode A are almost all small, single-author and made in 2026; most have fewer than 15 stars.

### Cited Findings

#### Mode A: automatic, no keypress
| Repository | Stars | License | Language | Created | Last commit | Last release | Platforms | Text access and model | Customization, languages, notes | Evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| [killian-dunne/typo](https://github.com/killian-dunne/typo) | 0 | MIT | Swift | 2026-12-27 | 2026-12-27 | no release | macOS 26, Apple silicon | AX read; AX write in native apps, select and type in Chromium; local Gemma through llama.cpp (3.35 GB) | Sentence level. Timing: while typing, 1.5 s, 3 s or manual. 23 languages. No per-app list found. 3 commits, one day old | S |
| [Alexanderhnj/typefix](https://github.com/Alexanderhnj/typefix) | 0 | MIT (LICENSE file) | Swift | 2026-11-16 | 2026-12-22 | v0.1.0 2026-11-16 | macOS 14+, Apple silicon | AX read and write, typed-key fallback; Hunspell, SymSpell and local Qwen3 0.6B | Clear typos auto-fixed, rest underlined (A plus B). English, Danish. App exclusion, learned words. Signed and notarized | S |
| [dsalehipour/TypeFix](https://github.com/dsalehipour/TypeFix) | 2 | MIT | Kotlin | 2026-06-24 | 2026-07-09 | android-v0.1.31 2026-07-09 | macOS 14+, Android 9+ | Key capture, then Backspaces and clipboard paste; Anthropic, OpenAI, Ollama, MLX or Apple model | Auto mode is opt-in (manual is default); fixes 0.6 to 4.0 s after a pause. No commit since July | S |
| [theregular/LocalAutocorrect](https://github.com/theregular/LocalAutocorrect) | 0 | none found | Swift | 2026-12-26 | 2026-12-28 | no release | macOS 14+ | CGEventTap and synthetic Unicode keys; NSSpellChecker | Word level only; the MLX grammar model runs only on a hotkey. Per-app exclusion. No license, so no right to fork | S |
| [chansty/backspace-bro](https://github.com/chansty/backspace-bro) | 0 | none found | Swift | 2026-03-10 | 2026-04-10 | no release | macOS 14+ | AX, plus a Chrome extension through localhost; SymSpell and cloud LLM only | Word and sentence. BYOK. No license; no commit since April | S |
| [4d1t-Codezz/typofix](https://github.com/4d1t-Codezz/typofix) | 0 | MIT (LICENSE file) | Python | 2026-10-22 | 2026-10-22 | no release | macOS, Windows | CGEventTap or keyboard hook, Backspaces and typed text; SymSpell-style | English, word level, Esc or Backspace to refuse. 4 commits | S |
| [VariableThe/SwiftType](https://github.com/VariableThe/SwiftType) | 1 | MIT | Swift | 2026-07-14 | 2026-12-21 | v1.0.10 2026-12-21 | macOS 15+ | CGEventTap; SymSpell and BK-tree | Word level, technical dictionaries. Ad hoc signed. README publishes no benchmark | R, partial S |
| [FuJacob/cotabby](https://github.com/FuJacob/cotabby) | 1169 | AGPL-3.0 | Swift | 2026-04-04 | 2026-12-12 | v0.7.0-beta 2026-11-23 | macOS 14+ | AX read; synthetic Unicode key, clipboard or AX insert; NSSpellChecker/SymSpell for typos, local GGUF, Apple or OpenAI-compatible for completion | Mainly D. Automatic typo fix is a setting, OFF by default, word level after Space. Disabled-app rules, per-app shortcuts, 9 spelling dictionaries | S |
| [feynnon/sokki](https://github.com/feynnon/sokki) | 13 | MIT, but autocorrect crates GPL-3.0 | Rust | 2026-11-18 | 2026-12-28 | v0.2.176 2026-12-28 | macOS 14.2+, Windows 10/11 (beta) | AX or UI Automation read, select and type; phone-style word model | Part of a dictation app. On by default. English, German. Skips Apple apps, terminals, code editors | S |
| [uriva/retype](https://github.com/uriva/retype) | 11 | MIT | Rust | 2026-11-30 | 2026-12-28 | v0.3.20 2026-12-28 | macOS, Windows, Linux | CGEventTap; WH_KEYBOARD_LL and SendInput; evdev on Linux. Small local GRU and MLP models | English and Hebrew; also fixes wrong keyboard layout. Very active | S |
| [TypenApp/typen](https://github.com/TypenApp/typen) | 0 | MIT (LICENSE file) | Python | 2026-11-04 | 2026-12-28 | v3.4.0 2026-12-28 | Windows, macOS, Linux | Low-level hook and SendInput; CGEventTap; X11 XRecord; IBus on Wayland. Lexicon and personal language model | English. Grammar model is described as an optional layer; not confirmed working | S, partial |
| [tapcorrect/TapCorrect](https://github.com/tapcorrect/TapCorrect) | 5 | GPL-3.0 | C++ | 2026-11-28 | 2026-12-27 | no release | Windows 10/11, Ubuntu | TSF text service; IBus. Dictionary | English, German, Spanish. Learned words, one-click app exclusion. Not code-signed | S |
| [Mimezu/WinAutocorrect](https://github.com/Mimezu/WinAutocorrect) | 0 | none found | Rust | 2026-12-04 | 2026-12-17 | v0.3.6 2026-12-17 | Windows 10/11 | Keyboard hook, UI Automation, SendInput. Local Qwen3 0.6B through llama.cpp re-reads the sentence | English, French. Strong design, but no license found, so no right to fork | S, partial |
| [Loafyy95/autocorrect](https://github.com/Loafyy95/autocorrect) | 0 | MIT | Python | 2026-12-12 | 2026-12-13 | no release | Windows 10/11 | Keyboard hook, Backspaces, typed text. SymSpell or local Qwen2.5 3B for words; LanguageTool for sentences | Allow and block lists. 2 commits | S |
| [saihardhikreddy/ghosttext](https://github.com/saihardhikreddy/ghosttext) | 0 | MIT | Python | 2026-11-20 | 2026-12-27 | v0.1.3 2026-11-21 | Windows | Keyboard hook, SendInput. Dictionary autocorrect; local Qwen2.5 1.5B for ghost text only | A plus D. App exclusions | S, partial |
| [MatthewJunkins445/autofixer](https://github.com/MatthewJunkins445/autofixer) | 0 | MIT | Python | 2026-12-20 | 2026-12-21 | no release | Windows | Keyboard hook, SendInput; UI Automation for undo | English word level, learns from user corrections, per-app off. No LLM | S, partial |
| [Darkside7925/GPU-accelerated-autocorrect](https://github.com/Darkside7925/GPU-accelerated-autocorrect) | 0 | none found | Python | 2026-07-12 | 2026-07-14 | no release | Windows | Keyboard hook, SendInput; Ollama as last layer | Author calls it a personal tool, not a product. No license; no commit since July | R |
| [RanvirRox/EkaKey-autocorrect-globally](https://github.com/RanvirRox/EkaKey-autocorrect-globally) | 113 | MIT | Dart | 2025-12-28 | 2026-01-01 | v1.0.1 2025-12-31 | Windows | C++ hook, SendInput; phonetic and trie | Learns from undo. 8 commits, idle since 2026-01-01 | R |
| [maximeallanic/ibus-llm-assist](https://github.com/maximeallanic/ibus-llm-assist) | 1 | MIT | Python | 2026-10-20 | 2026-12-07 | no release | Linux (GNOME Wayland tested) | IBus engine, surrounding text. Local Gemma 4 E2B on llama.cpp | Corrects each finished sentence. Any directly typed language; not Vietnamese Telex, Chinese, Japanese, Korean. Tested in GTK 4 and Chrome only | S |
| [baronmuh/linuxboard](https://github.com/baronmuh/linuxboard) | 0 | MIT | Python | 2026-12-17 | 2026-12-19 | v1.0.3 2026-12-17 | Linux | IBus; learned vocabulary | English plus languages learned from text files. Application exclusions | R |
| [segfawlt/smartkey](https://github.com/segfawlt/smartkey) | 0 | GPL-3.0 | Rust | 2026-11-04 | 2026-12-24 | v0.4.2 2026-12-09 | Linux | Fcitx5, IBus experimental; rules, no machine learning | Author warns of alpha state and a large redesign | R |

#### Mode B: live underline or popup, the user accepts
| Repository | Stars | License | Language | Created | Last commit | Last release | Platforms | Text access and model | Customization, languages, notes | Evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| [Automattic/harper](https://github.com/Automattic/harper) | 18652 | Apache-2.0 | Rust | 2023-10-22 | 2026-12-26 | v3.4.0 2026-12-08 | macOS, Windows x64 installer in v3.4.0 | macOS: AX (default handler rewrites AXValue; special handlers for Mail and Discord). Windows: UI Automation ValuePattern. Rule engine, no LLM | English only. Per-app integrations, dictionary. Most mature base | S |
| [mebokihq/meboki](https://github.com/mebokihq/meboki) | 87 | GPL-3.0 | Swift | 2026-11-19 | 2026-12-24 | v1.0.14 2026-12-24 | macOS 14+, Apple silicon | AX; Gemma 4 on llama.cpp, Apple model or BYOK cloud | English, 4 beta languages. Per-app On/Casual/Off. Official signed build has a 7-day trial, then a limited free mode | R, partial S |
| [PhilipSchmid/textwarden](https://github.com/PhilipSchmid/textwarden) | 66 | Apache-2.0 | Swift | 2025-11-09 | 2026-12-26 | v0.9.1 2026-12-15 | macOS 14+ | AX with per-app strategies, clipboard fallback, browser extensions; Harper, LanguageTool, Apple or other LLM | Per-app and website rules, dictionary. Best published app coverage table | S |
| [gaurabh-pei/nogrammerly](https://github.com/gaurabh-pei/nogrammerly) | 18 | MIT | Swift | 2026-10-14 | 2026-12-12 | v1.5.3 2026-12-12 | macOS, Windows beta, iOS beta | AX, UI Automation, iOS keyboard; Harper and on-device OS models | Honest compatibility table; Word, Teams, Slack untested on Windows | R |
| [Blueturboguy07/gspot](https://github.com/Blueturboguy07/gspot) | 17 | AGPL-3.0 | Rust | 2026-10-18 | 2026-12-27 | v0.2.11 2026-12-27 | macOS, Windows | AX, UI Automation; Harper in process | Side panel plus underlines | R |
| [wangrui-uk/nib](https://github.com/wangrui-uk/nib) | 0 | MIT | Swift | 2026-11-27 | 2026-12-18 | v2.4.0 2026-12-18 | macOS | BYOK cloud AI | Live underlines, 13 editable styles. Has a whole-field hotkey fix | R |
| [abgnydn/nib](https://github.com/abgnydn/nib) | 0 | MIT | Rust | 2026-05-20 | 2026-10-06 | v2.1.0 2026-08-11 | macOS | Harper and Qwen3 0.6B local; clipboard fallback in browsers and Electron | README says full features only in native Cocoa apps | R |
| [Sttark/sttark-grammar](https://github.com/Sttark/sttark-grammar) | 0 | none found | Swift | 2026-10-01 | 2026-12-23 | v1.228 2026-12-23 | macOS | Claude; needs company-issued API keys | Internal company tool. No license | R |
| [modakoda/grammar-review](https://github.com/modakoda/grammar-review) | 0 | none found | Swift | 2026-10-19 | 2026-12-28 | v2026.1227.0130 2026-12-27 | macOS | macOS spellchecker, Harper, optional LLM | Multilingual. No license | R |
| [tiagocolombo/aure](https://github.com/tiagocolombo/aure) | 2 | MIT | Swift | 2026-09-26 | 2026-11-23 | v0.4.4 2026-10-17 | macOS | AX; local LLM | Early development by its own README | R |
| [ChrisZiraldo/GrammarBar](https://github.com/ChrisZiraldo/GrammarBar) | 1 | none found | Swift | 2026-07-21 | 2026-11-10 | v0.0.4 2026-11-10 | macOS 13+, Apple silicon | AX; llama.cpp | Suggests after a pause; Ctrl+Return accepts. No license | R |
| [Midielhg/harper-windows](https://github.com/Midielhg/harper-windows) | 0 | Apache-2.0 | Rust | 2026-10-27 | 2026-11-05 | no release | Windows | UI Automation; paste to apply | Harper fork; no commit since 2026-11-05. README reports fixes went from about 4,700 ms typed to 19 to 26 ms pasted | R |
| [harshverse-svg/typing-buddy](https://github.com/harshverse-svg/typing-buddy) | 6 | MIT | Python | 2026-10-30 | 2026-10-30 | v1.0.2 2026-10-30 | Windows | Popup near the caret; offline | English, Hinglish. F2 to F4 or Tab accepts | R |
| [hunglinhpt/TextVN](https://github.com/hunglinhpt/TextVN) | 14 | GPL-3.0-or-later (LICENSE file) | Rust | 2026-09-26 | 2026-12-27 | no release | Windows, macOS, Linux | System input method; local rules, no network | Vietnamese Telex and VNI plus Vietnamese and English spelling and grammar hints after about 1 s. Suggest-only by default; README says this can be changed | R |
| [ARahim3/tuipo](https://github.com/ARahim3/tuipo) | 45 | Apache-2.0 | Rust | 2026-06-01 | 2026-10-08 | v0.2.0 2026-10-08 | Terminals | not checked | Underlines typos inside terminal apps such as Claude Code | R (description) |

#### Mode C: hotkey or trigger
| Repository | Stars | License | Language | Created | Last commit | Last release | Platforms | Text access and model | Customization, languages, notes | Evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| [theJayTea/WritingTools](https://github.com/theJayTea/WritingTools) | 2586 | GPL-3.0 | Swift | 2024-10-13 | 2026-08-19 | Win_v9+mac_OS_v6.1 2026-05-10 | Windows, Linux, macOS | Clipboard copy and paste; Gemini, OpenAI-compatible, Ollama, MLX | Editable prompt buttons (options.json). Wayland has caveats; Word loses rich text | S |
| [Musheer360/SwiftSlate](https://github.com/Musheer360/SwiftSlate) | 719 | MIT | Kotlin | 2026-02-28 | 2026-12-24 | v1.0.85 2026-12-24 | Android | Trigger text such as ?fix; Gemini, Groq, OpenAI-compatible | Custom commands | R |
| [Musheer360/SwiftSlate-Desktop](https://github.com/Musheer360/SwiftSlate-Desktop) | 41 | MIT | Python | 2026-07-08 | 2026-12-14 | no release | Windows | Same idea as the Android app | Not checked in detail | R (description) |
| [imaxisXD/iris](https://github.com/imaxisXD/iris) | 129 | GPL-3.0 | Rust | 2026-11-07 | 2026-12-27 | v0.17.0 2026-12-27 | macOS, Windows | AX; own fine-tuned Gemma models | Shortcut then Replace, or a double-tap Quick Fix | R |
| [mekedron/ClipSlop](https://github.com/mekedron/ClipSlop) | 43 | MIT | Swift | 2026-04-03 | 2026-12-23 | v2.3.0 2026-07-26 | macOS | Hotkey; ChatGPT, Claude, Ollama | Prompt pipelines | R |
| [foldl/WritingTools](https://github.com/foldl/WritingTools) | 33 | MIT | Pascal | 2024-10-31 | 2026-09-14 | v1.7 2026-06-23 | Windows | Hotkey; LLM | Pascal implementation | R (description) |
| [harentius/GrammifyAI](https://github.com/harentius/GrammifyAI) | 27 | MIT | Swift | 2024-08-11 | 2026-12-12 | 0.18.0 2026-12-12 | macOS | not checked | Word-level diffs | R (description) |
| [nareshnavinash/GhostEdit](https://github.com/nareshnavinash/GhostEdit) | 18 | none found | TypeScript | 2026-03-17 | 2026-10-08 | v1.9.0 2026-10-08 | not checked | Hotkey | No license detected | R (description) |
| [TheHolyOneZ/ZyntaxAI](https://github.com/TheHolyOneZ/ZyntaxAI) | 16 | GPL-3.0 | Rust | 2026-08-06 | 2026-12-10 | v1.0.3 2026-12-10 | Windows, Linux, macOS | Hotkey; Gemini and others |  | R (description) |
| [AmrZriek/Stet](https://github.com/AmrZriek/Stet) | 8 | GPL-3.0 | Rust | 2026-06-09 | 2026-12-19 | v2.0.0 2026-12-19 | Windows | F9 review, F10 silent spelling; local model | Edits verified by read-back. Repository description says autocorrect, README shows hotkey | R |
| [iyazerski/fettle](https://github.com/iyazerski/fettle) | 7 | MIT | Go | 2026-11-07 | 2026-12-18 | v0.7.0 2026-12-18 | macOS | not checked | Fix, rewrite, translate, dictate | R (description) |
| [cafali-com/itzam](https://github.com/cafali-com/itzam) | 5 | GPL-3.0 | Rust | 2026-12-11 | 2026-12-26 | v0.1.3 2026-12-26 | macOS, Windows, Linux | Select then hotkey; local model |  | R |
| [LStoneyy/kallilex](https://github.com/LStoneyy/kallilex) | 3 | Apache-2.0 | Rust | 2026-08-19 | 2026-10-26 | v0.7.0 2026-10-26 | Windows confirmed, others not checked | UI Automation, clipboard fallback |  | search result |
| [Cycatz/Altype](https://github.com/Cycatz/Altype) | 7 | MIT | Python | 2026-12-09 | 2026-12-20 | v0.2.0 2026-12-11 | Linux | Fcitx5 module, IBus experimental; any LLM, CLI or script | Keeps the user's existing input method working. Trigger Alt+/ | R |
| [patrickloeber/ai-typing-assistant](https://github.com/patrickloeber/ai-typing-assistant) | 324 | MIT | Python | 2024-02-27 | 2024-02-28 | no release | script | Ollama | Tutorial script, abandoned since 2024-02 | R (description) |
| [ivanfioravanti/autogram](https://github.com/ivanfioravanti/autogram) | 82 | MIT | Python | 2024-02-04 | 2024-02-05 | no release | macOS | Automator shortcut; Ollama, MLX | Abandoned since 2024-02 | R (description) |

#### Mode D: ghost text
| Repository | Stars | License | Language | Created | Last commit | Last release | Platforms | Text access and model | Customization, languages, notes | Evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| [johnbean393/KeyType](https://github.com/johnbean393/KeyType) | 592 | MIT | Swift | 2026-05-31 | 2026-08-29 | v1.8.0 2026-08-29 | macOS 14+ | Local LLM; Tab accepts | No commit since 2026-08-29 | R |
| [nilava/TabType](https://github.com/nilava/TabType) | 67 | MIT | Swift | 2026-07-15 | 2026-10-09 | no release | macOS | On-device |  | R (description) |
| [mk668a/GhostType](https://github.com/mk668a/GhostType) | 38 | MIT | Swift | 2026-05-14 | 2026-08-11 | v1.0.0 2026-08-11 | macOS | Local; Tab accepts | GitHub detects MIT (a web summary said PolyForm; the API says otherwise) | R |
| [dario-valles/shadowtype](https://github.com/dario-valles/shadowtype) | 16 | MIT | Swift | 2026-06-09 | 2026-11-24 | v0.6.3 2026-10-08 | macOS | llama.cpp |  | R (description) |
| [andlsac/Sombra](https://github.com/andlsac/Sombra) | 12 | MIT | Swift | 2026-05-30 | 2026-06-08 | v0.6.3 2026-06-08 | macOS | llama.cpp and Metal | Also spell correction on Tab. Idle since 2026-06-08 | R (description) |
| [mekanismvibe/opentypist](https://github.com/mekanismvibe/opentypist) | 1 | MIT | C# | 2026-10-24 | 2026-11-08 | v0.4.1 2026-11-08 | macOS, Windows | llama.cpp; Qwen 3 1.7B or Gemma 4 E2B | Per-app accept keys | R |
| [bartekplus/FluentTyper](https://github.com/bartekplus/FluentTyper) | 78 | other/unrecognized | TypeScript | 2020-05-18 | 2026-12-16 | v2026.36.0 2026-12-16 | Chrome, Firefox, Edge only | Browser extension, on-device | Not system-wide | R |

#### Mode E: building blocks
| Repository | Stars | License | Language | Created | Last commit | Last release | Platforms | Text access and model | Customization, languages, notes | Evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| [languagetool-org/languagetool](https://github.com/languagetool-org/languagetool) | 15422 | LGPL-2.1 | Java | 2013-08-08 | 2026-12-28 | no release | Java server | Rule engine, HTTP API | Many languages; no GitHub releases | meta |
| [espanso/espanso](https://github.com/espanso/espanso) | 15031 | GPL-3.0 | Rust | 2019-08-30 | 2026-12-27 | v2.4.1 2026-09-02 | Windows, macOS, Linux | Text expander | Can hold a fixed typo dictionary; not a corrector. 47 open issues have Wayland in the title | R |
| [autokey/autokey](https://github.com/autokey/autokey) | 3915 | GPL-3.0 | Python | 2014-01-31 | 2026-05-31 | v0.96.0 2022-06-05 | Linux | Python automation | Last release 2022-06-05 | meta |
| [AutoHotkey/AutoHotkey](https://github.com/AutoHotkey/AutoHotkey) | 13718 | GPL-2.0 | C++ | 2009-11-25 | 2026-12-24 | v2.0.35 2026-12-19 | Windows | Hotstrings, hotkeys | Hotstrings fire with no keypress | meta |
| [kunkel321/AutoCorrect2](https://github.com/kunkel321/AutoCorrect2) | 57 | none found | AutoHotkey | 2024-04-13 | 2026-12-27 | no release | Windows | AutoHotkey v2 hotstrings | Large typo list plus tools; no license detected. Mode A, fixed list | R |
| [Hammerspoon/hammerspoon](https://github.com/Hammerspoon/hammerspoon) | 16626 | MIT | Objective-C | 2014-10-08 | 2026-11-22 | 1.1.1 2026-02-26 | macOS | Lua automation | Do not start new work on it ARCHIVED. | meta |
| [wolfgarbe/SymSpell](https://github.com/wolfgarbe/SymSpell) | 3507 | MIT | C# | 2014-03-25 | 2026-10-29 | v6.7.3 2025-01-04 | library | Fast word correction | Used by Cotabby, Typefix and others | meta |
| [nuspell/nuspell](https://github.com/nuspell/nuspell) | 274 | LGPL-3.0 | C++ | 2017-11-22 | 2026-09-11 | v5.1.9 2026-09-11 | library | Hunspell-compatible |  | meta |
| [hunspell/hunspell](https://github.com/hunspell/hunspell) | 2647 | LGPL-2.1 | C++ | 2015-06-11 | 2026-12-27 | v1.7.6 2026-10-26 | library | Spell checker |  | meta |
| [vale-cli/vale](https://github.com/vale-cli/vale) | 6580 | MIT | Go | 2017-02-05 | 2026-12-26 | v3.33.2 2026-12-26 | CLI | Prose linter | Moved from errata-ai. Not a live corrector | meta |
| [caderek/gramma](https://github.com/caderek/gramma) | 279 | ISC | JavaScript | 2019-07-18 | 2021-10-31 | v1.6.0 2021-10-31 | CLI | LanguageTool front end | Abandoned since 2021 | meta |
| [enigo-rs/enigo](https://github.com/enigo-rs/enigo) | 1817 | MIT | Rust | 2017-01-27 | 2026-12-07 | no release | Rust library | Key and mouse simulation |  | meta |
| [KeyboardKit/KeyboardKit](https://github.com/KeyboardKit/KeyboardKit) | 1923 | other/unrecognized | Swift | 2016-08-19 | 2026-12-21 | 11.4.0-beta.1 2026-12-21 | iOS | Keyboard SDK | License not recognized by GitHub; check before use | meta |
| [rime/librime](https://github.com/rime/librime) | 4811 | BSD-3-Clause | C++ | 2012-03-20 | 2026-12-22 | 1.19.0 2026-12-19 | library | Input method engine | Chinese | meta |
| [fcitx/fcitx5](https://github.com/fcitx/fcitx5) | 2673 | none found | C++ | 2015-08-04 | 2026-12-25 | 5.1.12 2025-01-23 | Linux | Input method framework | GitHub detects no license; check the repository | meta |
| [ibus/ibus](https://github.com/ibus/ibus) | 1016 | LGPL-2.1 | C | 2010-09-08 | 2026-12-27 | 1.5.35 2026-09-22 | Linux | Input method framework |  | meta |
| [grammarly/gector](https://github.com/grammarly/gector) | 987 | Apache-2.0 | Python | 2020-05-21 | 2022-10-13 | no release | Python | Tag-based grammar correction | No commit since 2022 | meta |
| [vipulraheja/coedit](https://github.com/vipulraheja/coedit) | 149 | none found | Shell | 2023-04-27 | 2024-09-23 | no release | Python | Instruction-tuned T5 | No license on the repository | meta |

#### Mobile keyboards and input methods
| Repository | Stars | License | Language | Created | Last commit | Last release | Platforms | Text access and model | Customization, languages, notes | Evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| [futo-org/android-keyboard](https://github.com/futo-org/android-keyboard) | 3667 | FUTO Source First 1.1 (not OSI open source) | C++ | 2024-05-07 | 2026-12-24 | 0.1.30 2026-08-04 | Android | Offline keyboard | Mode A on Android. Request to force autocorrect: issue 1843 (17 reactions) | R |
| [HeliBorg/HeliBoard](https://github.com/HeliBorg/HeliBoard) | 6961 | GPL-3.0 | Kotlin | 2022-03-09 | 2026-11-15 | v4.2 2026-10-12 | Android | Offline, dictionary | Moved from Helium314 | R |
| [LeanBitLab/LeanType](https://github.com/LeanBitLab/LeanType) | 1335 | GPL-3.0 | Kotlin | 2026-01-15 | 2026-12-28 | v4.4.6 2026-12-27 | Android | HeliBoard-family keyboard; optional local LLM plugin | Proofreading | R (plugin) |
| [Turtlecute33/WisprBoard](https://github.com/Turtlecute33/WisprBoard) | 24 | GPL-3.0 | Kotlin | 2026-04-12 | 2026-12-22 | v7.21.1 2026-12-22 | Android | HeliBoard fork; BYOK | AI text fix | R (description) |
| [florisboard/florisboard](https://github.com/florisboard/florisboard) | 8875 | Apache-2.0 | Kotlin | 2020-04-08 | 2026-12-22 | v0.5.2 2025-11-28 | Android | Keyboard |  | meta |
| [AnySoftKeyboard/AnySoftKeyboard](https://github.com/AnySoftKeyboard/AnySoftKeyboard) | 3412 | Apache-2.0 | Java | 2012-04-18 | 2026-12-25 | 1.14-r1 2026-12-10 | Android | Keyboard |  | meta |
| [qingjian-team/qingjian](https://github.com/qingjian-team/qingjian) | 8716 | GPL-3.0 | Rust | 2026-09-07 | 2026-12-28 | v0.4.2 2026-12-25 | cross-platform | On-device sentence model | Chinese pinyin correction. 8,716 stars in under 4 months; forks and watchers were not audited in depth | R |
| [xushengfeng/lime](https://github.com/xushengfeng/lime) | 940 | GPL-3.0 | TypeScript | 2025-11-27 | 2026-10-31 | 260205.0 2026-02-05 | Rime front end | Qwen3 0.6B | Chinese pinyin through an LLM server | R |
| [zoolapp/aime](https://github.com/zoolapp/aime) | 295 | MIT | Swift | 2026-10-01 | 2026-12-13 | v0.1.15 2026-12-13 | macOS | RIME, optional AI | Chinese | R |
| [scukeqi/Wisdom-Weasel](https://github.com/scukeqi/Wisdom-Weasel) | 382 | GPL-3.0 | C++ | 2025-12-17 | 2026-04-29 | v0.0.1 2026-03-15 | Windows | Rime Weasel fork with LLM | Chinese completion | R (description) |
| [waynedevvn/LynkKey](https://github.com/waynedevvn/LynkKey) | 0 | GPL-3.0 | Swift | 2026-12-23 | 2026-12-25 | no release | macOS, Windows | InputMethodKit and TSF; Apple model or BYOK | Vietnamese Telex and VNI. AI runs on request, not automatically | R, partial S |
| [khaphanspace/gonhanh.org](https://github.com/khaphanspace/gonhanh.org) | 790 | BSD-3-Clause | Rust | 2025-12-06 | 2026-12-28 | v1.0.165 2026-10-03 | macOS | Vietnamese input method | No AI found in the README opening | R |
| [tuyenvm/OpenKey](https://github.com/tuyenvm/OpenKey) | 992 | GPL-3.0 | C++ | 2019-02-01 | 2026-06-15 | 2.0.5 2022-03-19 | macOS, Windows, Linux | Vietnamese, Backspace technique | No AI | R |
| [xmannv/xkey](https://github.com/xmannv/xkey) | 563 | GPL-3.0 | Swift | 2025-12-16 | 2026-12-26 | v1.2.34-20261226 2026-12-26 | macOS | Vietnamese input method | Not checked for AI | R (description) |
| [LotusInputMethod/fcitx5-lotus](https://github.com/LotusInputMethod/fcitx5-lotus) | 593 | GPL-3.0 | C++ | 2026-02-17 | 2026-12-25 | v7.2.0 2026-12-25 | Linux | Vietnamese, Fcitx5 | Not checked for AI | R (description) |
| [bug-breeder/vant](https://github.com/bug-breeder/vant) | 0 | MIT | Rust | 2025-12-29 | 2026-03-17 | no release | macOS | InputMethodKit; RWKV-7 ghost text | Vietnamese Telex and VNI with AI prediction. 8 commits, idle since March | R |

#### Grammar models on Hugging Face (API, 2026-12-28)

| Model | License tag | Downloads, 30 days | Note |
|---|---|---|---|
| [vennify/t5-base-grammar-correction](https://huggingface.co/vennify/t5-base-grammar-correction) | CC BY-NC-SA 4.0 | 192,563 | Non-commercial |
| [grammarly/coedit-large](https://huggingface.co/grammarly/coedit-large) | CC BY-NC 4.0 | 11,788 | Non-commercial, 783M parameters |
| [pszemraj/grammar-synthesis-small](https://huggingface.co/pszemraj/grammar-synthesis-small) | Apache-2.0 and CC BY-NC-SA 4.0 | 3,000 | 77M parameters; the two tags conflict |
| [Unbabel/gec-t5_small](https://huggingface.co/Unbabel/gec-t5_small) | Apache-2.0 | 2,682 | From 2021 |
| [gotutiyan/gector-roberta-base-5k](https://huggingface.co/gotutiyan/gector-roberta-base-5k) | none in tags | 2,803 | GECToR port, 128M parameters |
| [Qwen/Qwen3-0.6B-Base](https://huggingface.co/Qwen/Qwen3-0.6B-Base) | Apache-2.0 | 479,445 | Used by Typefix (4-bit) to rank word fixes |
| [google/gemma-4-E2B-it](https://huggingface.co/google/gemma-4-E2B-it) | Apache-2.0 | 2,164,474 | Default model of ibus-llm-assist |

#### Leads that failed the check
- garoknows/keymend: the repository returned not found; the account exists. Three other repositories use the name, for example [tessie1993/keymend](https://github.com/tessie1993/keymend) (Windows, no license); not read.
- [kovalovkirill03-coder/typofix](https://github.com/kovalovkirill03-coder/typofix): an empty repository with no commits.
- [stepsergius/Klavko](https://github.com/stepsergius/Klavko) and [MrBiscuit/typemend-releases](https://github.com/MrBiscuit/typemend-releases): downloads only; no license or source language detected. Treat as closed source.
- [misaelmongiovi/grammarllm](https://github.com/misaelmongiovi/grammarllm) and [cmrfrd/GrammarLLM](https://github.com/cmrfrd/GrammarLLM): these constrain LLM output with formal grammars; they do not correct writing.
- [AashishH15/Lexicon](https://github.com/AashishH15/Lexicon) (248 stars): its own rich-text editor, not system-wide.
- [vendaverdadeira35-arch/grammarly-prem-basaron](https://github.com/vendaverdadeira35-arch/grammarly-prem-basaron): AVOID. It offers "Grammarly Premium", was made on 2026-12-25, has 133 stars and 0 forks, and holds only a README, images, a page and randomly named files. This pattern fits malware bait; the payload was not examined.

### Inferences
- "No license found" means there is no legal right to fork, even though the code is public. This removes WinAutocorrect, LocalAutocorrect and backspace-bro as bases unless the author adds a license.
- Star count is a weak quality signal here: the closest functional matches have 0 to 13 stars.

### Gaps
- GitHub search returns at most the top results per query, and many zero-star projects appear each week. Projects seen only in search results are not listed here.
- Awesome-lists: one [list of free Grammarly alternatives](https://github.com/dakotac1994/awesome-grammarly-alternative-free) was found but not followed.
- KeyboardKit, KeyLint, Lapsus and FluentTyper have license files that GitHub does not recognize; not read.

## Which repositories truly do mode A in all apps?

### Takeaway
None does it in all apps. Several do it with no keypress in most apps that expose their text or accept simulated keys. Only a few use a language model on whole sentences: killian-dunne/typo, dsalehipour/TypeFix (opt-in Auto mode) and backspace-bro (cloud) on macOS, WinAutocorrect on Windows, and ibus-llm-assist on Linux.

### Cited Findings

**1. killian-dunne/typo (macOS): claim confirmed, closest match**
- The default timing "While I type" plus delays of 1.5 s and 3 s, or manual — [Sources/Timing.swift](https://github.com/killian-dunne/typo/blob/dabaf0e/Sources/Timing.swift)
- It opens the focused field through Accessibility and picks a route: direct AX write, typed keys for Chromium, or terminal — [Sources/Field.swift](https://github.com/killian-dunne/typo/blob/dabaf0e/Sources/Field.swift)
- README limits: Google Docs and most games do not work; Chinese, Japanese, Korean and Thai do not work. Author's test: 91 of 100 typo sentences fully right against 42 for macOS, and 0 of 100 correct sentences changed — [README](https://github.com/killian-dunne/typo#readme)
- Those test sentences had typos added by a script, as the README itself says — [README](https://github.com/killian-dunne/typo#readme)

**2. dsalehipour/TypeFix (macOS, Android): confirmed, but automatic mode is not the default**
- Manual is the default; Auto fixes after a pause of 2 s by default. A fix is dropped if the user clicks elsewhere, uses the arrows, or presses Enter or Tab — [README](https://github.com/dsalehipour/TypeFix#readme)
- It deletes the typed characters with Backspaces, pastes the new text and restores only the plain-text clipboard, so images or rich text on the clipboard would be lost — [Sources/TypeFix/TextReplacer.swift](https://github.com/dsalehipour/TypeFix/blob/04975b7/Sources/TypeFix/TextReplacer.swift)

**3. maximeallanic/ibus-llm-assist (Linux): confirmed, best safety design**
- It corrects a finished sentence and rejects any answer that changes more than 30 % of the sentence, changes a number, or adds or drops a word — [llm_assist/correction.py](https://github.com/maximeallanic/ibus-llm-assist/blob/602facd/llm_assist/correction.py)
- Correction is tested in GTK 4 and Chrome 155 on Wayland. GTK 3, Qt, Electron and Firefox are untested; terminals are off — [docs/compatibility.md](https://github.com/maximeallanic/ibus-llm-assist/blob/602facd/docs/compatibility.md)

**4. Loafyy95/autocorrect (Windows): automatic is confirmed, "LLM grammar" is only partly true**
- Sentence fixes at `. ! ?` call LanguageTool, not the LLM. The LLM, or SymSpell without the optional package, handles single words that are not in the dictionary — [src/autocorrect/engine.py](https://github.com/Loafyy95/autocorrect/blob/b2a852e/src/autocorrect/engine.py)
- The README says "No network calls", but the first run downloads a Java runtime — [src/autocorrect/grammar.py](https://github.com/Loafyy95/autocorrect/blob/b2a852e/src/autocorrect/grammar.py)

**5. FuJacob/cotabby (macOS): the README understates it**
- The README lists only "one-key autocorrect" — [README](https://github.com/FuJacob/cotabby#readme)
- The code has "Automatically Fix Typos", which replaces a misspelled word right after Space — [SettingsIndex.swift](https://github.com/FuJacob/cotabby/blob/0a7bf97/Cotabby/UI/Settings/SettingsIndex.swift). The default is false — [SuggestionSettingsStore.swift](https://github.com/FuJacob/cotabby/blob/0a7bf97/Cotabby/Support/Settings/SuggestionSettingsStore.swift)
- This path is word level (NSSpellChecker or SymSpell), not LLM sentence correction — [SymSpellCorrector.swift](https://github.com/FuJacob/cotabby/blob/0a7bf97/Cotabby/Services/Spelling/SymSpellCorrector.swift)

**Other mode A projects confirmed in source**
- Alexanderhnj/typefix auto-fixes only clear cases and underlines the rest; author claims 91 % of typos fixed at 99.1 % precision with the model — [README](https://github.com/Alexanderhnj/typefix#readme)
- sokki re-reads the field before it writes and skips Apple's own apps, terminals and code editors. A code comment says it is off until switched on, but the settings code turns it on by default — [lib.rs](https://github.com/feynnon/sokki/blob/9841e9d/crates/sokki-autocorrect/src/lib.rs), [settings.rs](https://github.com/feynnon/sokki/blob/9841e9d/src-tauri/src/settings.rs)
- TapCorrect writes through a Windows TSF edit session and not through simulated keys — [src/tip/text_service.cpp](https://github.com/tapcorrect/TapCorrect/blob/eac497a/src/tip/text_service.cpp)
- retype applies typo fixes from its daemon with no hotkey — [src/daemon.rs](https://github.com/uriva/retype/blob/2056f36/src/daemon.rs)
- WinAutocorrect runs a background "second look" that sends the text before the caret to a local model after each word — [second_look.rs](https://github.com/Mimezu/WinAutocorrect/blob/main/crates/app/src/second_look.rs)

**Coverage failures shown by open issues**
- Harper Desktop: [4795](https://github.com/Automattic/harper/issues/4795) (no suggestions in Outlook, Spark or Chrome for one user on macOS 27.2), [5196](https://github.com/Automattic/harper/issues/5196) (Word), [4492](https://github.com/Automattic/harper/issues/4492) (iA Writer), [4371](https://github.com/Automattic/harper/issues/4371) (Obsidian formatting stripped)
- Cotabby: [822](https://github.com/FuJacob/cotabby/issues/822) (Slack and Codex), [264](https://github.com/FuJacob/cotabby/issues/264) (Google Docs), [616](https://github.com/FuJacob/cotabby/issues/616) (Obsidian)
- WritingTools: [150](https://github.com/theJayTea/WritingTools/issues/150) (start on boot), [145](https://github.com/theJayTea/WritingTools/issues/145) (hotkey). Its macOS code copies and pastes through the clipboard — [ClipboardCoordinator.swift](https://github.com/theJayTea/WritingTools/blob/0839d8c/macOS/WritingTools/Services/ClipboardCoordinator.swift)
- Espanso: [2766](https://github.com/espanso/espanso/issues/2766) (very slow on Wayland)
- Meboki: [1](https://github.com/mebokihq/meboki/issues/1) (1Password keeps Secure Input on, which stops it in every app)

**Vietnamese Telex and VNI**
- No mode A project was found that states support for Telex or VNI input.
- killian-dunne/typo lists Vietnamese — [README](https://github.com/killian-dunne/typo#readme) — but leaves Vietnamese typed without marks as it is — [docs/how-it-works.md](https://github.com/killian-dunne/typo/blob/dabaf0e/docs/how-it-works.md). No Telex, VNI or input method handling was found in its source.
- ibus-llm-assist says that Vietnamese Telex cannot use it yet — [README](https://github.com/maximeallanic/ibus-llm-assist#limitations)
- Cotabby detects composing input methods, names Vietnamese Telex, and switches to an IME-safe insert path — [CompositionInputModeClassifier.swift](https://github.com/FuJacob/cotabby/blob/0a7bf97/Cotabby/Support/Input/CompositionInputModeClassifier.swift). Its 9 spelling dictionaries do not include Vietnamese — [SpellingDictionaryCatalog.swift](https://github.com/FuJacob/cotabby/blob/0a7bf97/Cotabby/Models/Spelling/SpellingDictionaryCatalog.swift)
- TextVN is the best Vietnamese match: Telex and VNI plus Vietnamese and English error hints about 1 s after a pause; Ctrl+Space (macOS Option+Space) fixes the sentence. It only suggests by default, and the README says this can be changed — [README](https://github.com/hunglinhpt/TextVN#readme)
- LynkKey sends text to an AI service only on request — [README](https://github.com/waynedevvn/LynkKey#readme)

### Inferences
- There are two technical families. Key-hook tools (retype, Typofix, AutoFixer) work even where an app hides its text, but they see only what was just typed. Accessibility tools (Typo, Typefix) see the whole sentence, but fail where the app exposes no text.
- Vietnamese input methods that send simulated Backspaces are likely to conflict with key-hook correctors, because both edit the same characters. Not tested.

### Gaps
- Real behaviour in each app was not tested, because the task was read only.
- Whether TextVN's changed setting applies fixes with no keypress was not confirmed in source.

## What is the best base to fork for macOS, and for Windows?

### Takeaway
macOS: fork killian-dunne/typo (MIT) for the automatic sentence engine, and take app-compatibility ideas from TextWarden (Apache-2.0). Windows: there is no equal; use TapCorrect if GPL-3.0 is acceptable, or retype (MIT) if a permissive license is needed, and add a sentence LLM.

### Cited Findings

| Candidate | For | Against |
|---|---|---|
| [killian-dunne/typo](https://github.com/killian-dunne/typo) | MIT, about 4,650 lines of Swift, sentence LLM, undo | 3 commits, made 2026-12-27, macOS 26 only, 0 stars |
| [Alexanderhnj/typefix](https://github.com/Alexanderhnj/typefix) | MIT, macOS 14+, notarized, small 335 MB model, tests | English and Danish; mostly word level |
| [PhilipSchmid/textwarden](https://github.com/PhilipSchmid/textwarden) | Apache-2.0, 1,103 commits, [per-app strategy registry](https://github.com/PhilipSchmid/textwarden/blob/00c88a7/Sources/AppConfiguration/AppRegistry.swift), more than 30 apps listed | Mode B; terminals paused; Excel and Google Docs unsupported |
| [FuJacob/cotabby](https://github.com/FuJacob/cotabby) | 731 commits, IME-safe insert, automatic word fix exists | AGPL-3.0; automatic path is word level |
| [tapcorrect/TapCorrect](https://github.com/tapcorrect/TapCorrect) | Native TSF, no simulated keys, also Linux | GPL-3.0, no LLM, one word at a time |
| [uriva/retype](https://github.com/uriva/retype) | MIT, Rust, three systems, 305 commits | English and Hebrew; simulated keys |
| [Automattic/harper](https://github.com/Automattic/harper) | Apache-2.0, 5,108 commits, Windows installer in v3.4.0 | Mode B, English, no LLM. Windows fixes overwrite the whole field through [ValuePattern](https://github.com/Automattic/harper/blob/c0ea0b6/harper-desktop/src-tauri/src/windows_broker/automation_service.rs) |
| [Mimezu/WinAutocorrect](https://github.com/Mimezu/WinAutocorrect) | Closest Windows design: hook, UI Automation, local sentence model | No license found: ask the author first |

### Inferences
- Harper's Windows method can fail in apps with no writable ValuePattern (its own code logs this case) and probably loses rich formatting, because it sets plain text for the whole field.
- The edit guard in ibus-llm-assist (30 % limit, numbers and word count kept; MIT) is worth copying into any fork. It addresses the main risk of silent LLM edits: a changed meaning that the user does not see.
- Low risk path: use killian-dunne/typo first, then decide to fork. It already does most of the request, and the missing parts found here are a custom prompt, per-app rules and Vietnamese input method support.

### Gaps
- Latency on the user's own Mac is unknown; no independent benchmark was found for any mode A project.
- No user-editable prompt was found in killian-dunne/typo or dsalehipour/TypeFix, but the search was not exhaustive. TypeFix has a fixed system prompt in code and a user list of [protected words](https://github.com/dsalehipour/TypeFix/blob/04975b7/Sources/TypeFix/AppSettings.swift).
