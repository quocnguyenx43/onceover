# No tool found fixes everything everywhere

**Many tools come close, but I found no product or open source project that does all four parts of the request: works in every app, fixes text with no key press, fixes grammar as well as typos, and accepts your own instructions.** On macOS, [Charm](https://www.theodorehq.com/charm) is the closest match for automatic correction: it fixes spelling and some grammar while you type, but only in English. [Refine](https://refine.sh/) is the closest match for preferences: it accepts custom prompts, has settings for each app and lists Vietnamese, but you press Tab to accept each fix. The closest open source project is [killian-dunne/typo](https://github.com/killian-dunne/typo), which fixes typing slips automatically but leaves grammar as typed. For Vietnamese, [TextVN](https://github.com/hunglinhpt/TextVN) is the best fit found, because it is the Input Method itself and has an optional automatic mode for safe fixes. My recommendation is to test Refine and TextVN first, then fork only if you still want silent grammar correction.

**Nobody installed or tested any tool for this report.** It uses vendor pages, documentation and source code, read up to 2026-12-28. "Works in every app" is always a vendor or author claim.

## Five tools come closest, and each one misses a different part

| Rank | Tool | Automatic | Grammar | Your own instructions | Vietnamese | Main gap |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | [Charm](https://www.theodorehq.com/charm) (macOS, $19.99 once) | Yes | Some | No. Switches for each app, dictionary, replacements | No | English only; no Google Docs |
| 2 | [Refine](https://refine.sh/) (macOS, grammar checks free, other features $38 once) | No. Tab accepts | Yes | **Yes**, a prompt for each check | **Listed** | You must accept each fix |
| 3 | [killian-dunne/typo](https://github.com/killian-dunne/typo) (macOS 26, MIT) | Yes | No | No prompt setting found | Listed, with limits | Published 2026-12-27, 3 commits, 0 stars |
| 4 | [TextVN](https://github.com/hunglinhpt/TextVN) (macOS, Windows, Linux, GPL-3.0) | Optional | A few rules | No prompt. Modes, dictionary, off for each app | **Yes, with English** | Rules, not a Large Language Model (LLM) |
| 5 | [dsalehipour/TypeFix](https://github.com/dsalehipour/TypeFix) (macOS, Android, MIT) | Optional, after a pause | Not a stated goal | Model choice and protected words; the prompt is in the code | Not stated | No commit since 2026-07-09 |

I ranked for a macOS user, and I gave the most weight to automatic correction in all apps. If Vietnamese matters more to you than hands-free fixes, put Refine and TextVN first. On Windows, the nearest products are [Typo](https://typoapp.ai/en/) and [AutoCorrect PC](https://www.autocorrectforpc.com/).

**Two pairs of names are easy to confuse:**

| Name | What it is |
| --- | --- |
| [Typo, typoapp.ai](https://typoapp.ai/en/) | Closed product for Mac and Windows, with paid plans |
| [killian-dunne/typo](https://github.com/killian-dunne/typo) | A different, open source app for macOS 26 |
| [dsalehipour/TypeFix](https://github.com/dsalehipour/TypeFix) | macOS and Android; an LLM rewrites text after a pause |
| [Alexanderhnj/typefix](https://github.com/Alexanderhnj/typefix) | A different macOS app; fixes clear typos and underlines the rest; English and Danish |

**About Skydive and Grok Bot.** Both are agents. [OpenAI describes Skydive](https://openai.com/index/meet-skydive/) as an interface that turns words into actions on your desktop. Grok Bot works from [its own cloud computer](https://www.lindy.ai/blog/grok-bot) (secondary source). I found no documentation that either one corrects your typing. I infer that you mean "always present, like these". Skydive also accepts [rules and preferences](https://learn.chatgpt.com/docs/features/skydive), which fits the second half of your request.

## "Automatic" has two meanings: fix the typo, or fix the grammar

Use one input, `i has went there`. Every word in it is a real word, so a typo corrector has almost nothing to fix. The table shows the expected behavior from each tool's documentation or code. These are inferences, not test results.

| Mode | What you do | Expected result | Example tool |
| --- | --- | --- | --- |
| Automatic, typos only | Nothing | `i has went there` or `I has went there` | killian-dunne/typo, Typo (typoapp.ai) |
| Automatic, with grammar | Nothing | `I went there` is the goal | Charm, Loafyy95/autocorrect |
| Underline and accept | Look, then press Tab or click | `I went there` | Refine, Grammarly, macOS 27 |
| Hotkey | Press a shortcut | `I went there`, or any style you ask for | RewriteBar, PowerToys |
| Autocomplete | Press Tab for the next words | `i has went there yesterday` | Cotypist |

This difference changes the ranking:

- **killian-dunne/typo** reads the whole sentence, but its documentation says that [slang, short forms, grammar and word choice stay as typed](https://github.com/killian-dunne/typo/blob/dabaf0e/docs/how-it-works.md).
- **TypeFix** tells its model to [fix typing mistakes and never add or drop words](https://github.com/dsalehipour/TypeFix/blob/04975b7/Sources/TypeFix/CorrectionSupport.swift).
- **Backspace Bro** tells its model [not to change grammar](https://github.com/chansty/backspace-bro/blob/HEAD/BackspaceBro/BackspaceBro/LLM/CloudLLMService.swift).
- **Charm** gives [lowercase starts, missing apostrophes and a missing "a" or "the"](https://www.theodorehq.com/charm/ai-info) as examples of its automatic grammar fixes. It does not promise to fix `has went`. Test that sentence first.

```mermaid
flowchart LR
    K["You type: i has went there"] --> A["Automatic: text changes by itself"]
    K --> B["Underline: you see a mark"]
    K --> C["Hotkey: nothing happens yet"]
    K --> D["Autocomplete: next words appear"]
    B --> B2["Tab or click"]
    C --> C2["Shortcut"]
    D --> D2["Tab"]
    A --> R["Changed text"]
    B2 --> R
    C2 --> R
    D2 --> N["Longer text, error can stay"]
```

## Inventory: more than 60 tools, grouped by what you must do

**Evidence labels:** V = vendor or author claim. S = confirmed in source code, not in use. X = search extract or secondary source only. "Not stated" means that the pages read do not say it. Prices are the prices shown on the pages read.

### Automatic: no key press

| Tool | Type | Platform | Coverage and gaps | Customization | Local or cloud | Vietnamese | Price or license | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [Charm](https://www.theodorehq.com/charm) | Commercial | macOS 14+, Apple Silicon | Browsers and most apps; not Google Docs, password fields or terminals; code editors need the shortcut | Features on or off for each app and website, dictionary, two built-in models | Local | No | $19.99 once | V |
| [Typo (typoapp.ai)](https://typoapp.ai/en/) | Commercial | macOS 12+, Windows 10/11 | Not in password fields, terminals or code editors | Own words, dictionary import | Local | Experimental starter pack | EUR 5.90/month or 49/year; free credits | V |
| [Layouto](https://layouto.app/) | Commercial | macOS 13+ | Exception list; words only | Own words, snippets | Local | Keyboard layout: yes. Autocorrect: not named | $2.99/month or $19.99/year | V |
| [Untypo](https://untypo.app/) | Commercial | macOS | Fixes when you press Return | Exceptions, own key, tone | Local and cloud | Not listed | EUR 39 once with own key | V |
| [Caramba Switcher Pro](https://apps.apple.com/us/app/caramba-switcher-autocorrect/id1565826179?mt=12) | Commercial | macOS | Mainly wrong keyboard layout | Word exceptions | Not stated | Not stated | $6.99/year | V |
| [Typesfast](https://typesfast.ai/) | Commercial | macOS | Early access page only | Not stated | Not stated | Not stated | Not stated | V |
| [AutoCorrect PC](https://www.autocorrectforpc.com/) | Commercial | Windows 10/11 | Words are automatic; sentence grammar needs a click | Own words, hotkeys, app exclusions | Local | Not named | [$19.99/year or $39.99 once](https://www.autocorrectforpc.com/pricing) | V |
| [PhraseExpress](https://phraseexpress.com/features/spelling-correction) | Commercial | Windows, Mac, iOS | Known typos; learns yours | Phrase lists | Not stated | Not stated | One-time license | V |
| [macOS autocorrect](https://support.apple.com/guide/mac-help/typing-suggestions-correct-mistakes-mac-mchlp2299/mac) | Built in | macOS | "In many macOS apps", not all | On or off | Not stated | Not confirmed | Free | V |
| [Gau](https://gau.io.vn/) | Freeware | macOS 12+, Windows 10 | Fixes common Vietnamese mistypes | Dictionary, settings for each app | Not stated | **Yes** | Free, closed source | V |
| [TextVN](https://github.com/hunglinhpt/TextVN) | Open source | macOS 13+, Windows, Linux | Any app that accepts the Input Method; automatic mode is off by default | [Three modes](https://github.com/hunglinhpt/TextVN/blob/HEAD/docs/user-guide.md), dictionary, off for each app | Local | **Yes, with English** | GPL-3.0-or-later | V, part S |
| [killian-dunne/typo](https://github.com/killian-dunne/typo) | Open source | macOS 26, Apple Silicon | Not Google Docs or most games | [Timing](https://github.com/killian-dunne/typo/blob/dabaf0e/Sources/Timing.swift); no list of apps found | Local, 3.35 GB model | Listed; text without marks stays as typed | MIT | S |
| [dsalehipour/TypeFix](https://github.com/dsalehipour/TypeFix) | Open source | macOS 14+, Android 9+ | Sees only new typing; stops if you click or press Enter | Any model, delay of 0.6 to 4.0 s, protected words | Both | Not stated | MIT | S |
| [Alexanderhnj/typefix](https://github.com/Alexanderhnj/typefix) | Open source | macOS 14+, Apple Silicon | Some Electron and web views are limited | App exclusion, learned words | Local, 335 MB model | No | MIT | S |
| [Cotabby](https://github.com/FuJacob/cotabby) | Open source | macOS 14+ | Word fix after Space; [off by default](https://github.com/FuJacob/cotabby/blob/0a7bf97/Cotabby/Support/Settings/SuggestionSettingsStore.swift) | Rules for each app, models | Local or own endpoint | Detects Telex input; no Vietnamese dictionary | AGPL-3.0 | S |
| [Backspace Bro](https://github.com/chansty/backspace-bro) | Source visible | macOS 14+ | Words and sentences; skips terminals | Three strength levels, app list | Local words, cloud sentences | Not stated | No license found | S |
| [LocalAutocorrect](https://github.com/theregular/LocalAutocorrect) | Source visible | macOS 14+ | Words only; grammar on a hotkey | App exclusion | Local | Not stated | No license found | S |
| [SwiftType](https://github.com/VariableThe/SwiftType) | Open source | macOS 15+ | Words only | Technical dictionaries | Local | Not stated | MIT | V, part S |
| [sokki](https://github.com/feynnon/sokki) | Open source | macOS, Windows beta | Part of a dictation app; skips terminals and code editors | Not checked | Local | No (English, German) | GPL-3.0 as shipped | S |
| [retype](https://github.com/uriva/retype) | Open source | macOS, Windows, Linux | Words and wrong layout | Not checked | Local | No (English, Hebrew) | MIT | S |
| [Typen](https://github.com/TypenApp/typen) | Open source | Windows, macOS, Linux | Words; grammar layer is optional | Personal language model | Local | No (English) | MIT | Part S |
| [typofix (4d1t-Codezz)](https://github.com/4d1t-Codezz/typofix) | Open source | macOS, Windows | Words; 4 commits | Esc or Backspace refuses a fix | Local | No (English) | MIT | S |
| [TapCorrect](https://github.com/tapcorrect/TapCorrect) | Open source | Windows, Ubuntu | Uses the Windows text service, not simulated keys | App exclusion, learned words | Local | No | GPL-3.0 | S |
| [WinAutocorrect](https://github.com/Mimezu/WinAutocorrect) | Source visible | Windows 10/11 | A small LLM reads the text again after each word | Not checked | Local | No (English, French) | No license found | Part S |
| [Loafyy95/autocorrect](https://github.com/Loafyy95/autocorrect) | Open source | Windows 10/11 | **Words and sentence grammar** through LanguageTool | Allow and block lists | Local | Not stated | MIT | S |
| [ghosttext](https://github.com/saihardhikreddy/ghosttext), [autofixer](https://github.com/MatthewJunkins445/autofixer), [EkaKey](https://github.com/RanvirRox/EkaKey-autocorrect-globally) | Open source | Windows | Words only | App exclusion in the first two | Local | Not stated | MIT | Part S |
| [ibus-llm-assist](https://github.com/maximeallanic/ibus-llm-assist) | Open source | Linux, GNOME Wayland | **Full sentence and grammar**; tested by its author in GTK 4 and Chrome | Model server | Local by default | Not with Telex | MIT | S |
| [linuxboard](https://github.com/baronmuh/linuxboard), [smartkey](https://github.com/segfawlt/smartkey) | Open source | Linux | Input Method based; smartkey is alpha | App exclusion in linuxboard | Local | Not stated | MIT; GPL-3.0 | V |

**The Charm conflict is resolved: browsers are automatic.** One research note said that browsers need the shortcut. The current product page says that Charm corrects as you type [in every browser and in web apps from version 1.0.72](https://www.theodorehq.com/charm). The shortcut (Option-Command-V) is still necessary in code editors, Google Docs and some online document editors. Charm's own [comparison page](https://www.theodorehq.com/charm/blog/best-autocorrect-for-mac) also names Slack, Notion and Obsidian as automatic. I found no public changelog, so the release date of 1.0.72 is unknown. All of this is a vendor claim.

### Underline and accept: live detection, you confirm

| Tool | Type | Platform | Coverage and gaps | Customization | Local or cloud | Vietnamese | Price or license | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [Refine](https://refine.sh/) | Commercial | macOS 14+ | Apps that expose text; others use its Floating Editor | **Custom prompts, settings for each app**, own key | Local by default | **Listed** | Grammar checks free; $38 once | V |
| [Grammarly](https://www.grammarly.com/desktop/windows), now with Superhuman Go | Commercial | macOS, Windows, mobile | Most apps; VS Code and some others are [reported as unsupported](https://support.grammarly.com/hc/en-us/articles/4428282986893-Grammarly-for-Mac-doesn-t-work-in-certain-apps-for-Mac) (X) | Suggestion types, app blocking, tone | Cloud | **Listed** | Free; [Pro $12/month as shown](https://www.grammarly.com/plans) | V |
| [Apple proofreading](https://www.apple.com/apple-intelligence/) | Built in | macOS 27, iOS 27 | "Virtually anywhere you type" | None found | Not checked | Apple Intelligence: yes. Proofreading: not confirmed | Free | V; [review](https://www.macstories.net/stories/macos-27-the-macstories-review/9/) |
| [LanguageTool](https://languagetool.org/mac-desktop) | Commercial | macOS, Windows | A short list of apps | Rules, dictionary, style guide | Cloud, or your own server | Not in the [open source modules](https://github.com/languagetool-org/languagetool/tree/HEAD/languagetool-language-modules) | Free and Premium | V |
| [ProWritingAid](https://prowritingaid.com/download/desktop) | Commercial | macOS, Windows | Named apps, long documents | Reports | Not stated | Not stated | Paid plans | V |
| [QuillBot](https://quillbot.com/app/windows), [Sapling](https://sapling.ai/desktop/windows) | Commercial | Windows | Widget in named apps | Pause for each app; snippets | Not stated | Not stated | Free and paid | X; V |
| [Off Grid AI Scribe](https://getoffgridai.co/articles/how-to-check-grammar-and-spelling-in-every-app-on-linux-in-2026-private-on-device/) | Commercial | Linux | Live underlines need X11; hotkey on Wayland | **Markdown style guide**, learns from refusals | Local | Not stated | $39.99 once, promotion | V |
| [Antidote](https://www.antidote.info/en/buy) | Commercial | Desktop | Integrations, not every app | Not checked | Not checked | No (English, French) | Paid | V |
| [Harper](https://github.com/Automattic/harper) | Open source | macOS, Windows | Handlers for each app; [open bugs in Word](https://github.com/Automattic/harper/issues/4126) and [Obsidian](https://github.com/Automattic/harper/issues/4371) | Dictionary, app integrations | Local rules | No; [underlines other languages](https://github.com/Automattic/harper/issues/5349) | Apache-2.0 | S |
| [TextWarden](https://github.com/PhilipSchmid/textwarden) | Open source | macOS 14+ | Good public app table; not Google Docs | Rules for apps and websites, choice of engine | Local by default | Not confirmed | Apache-2.0 | S |
| [Meboki](https://github.com/mebokihq/meboki) | Open source | macOS 14+ | Not Google Docs | On, Casual or Off for each app; own key | Local or cloud | Not listed | GPL-3.0; signed build has a trial | V, part S |
| [nogrammerly](https://github.com/gaurabh-pei/nogrammerly), [gspot](https://github.com/Blueturboguy07/gspot) | Open source | macOS, Windows | Both use Harper | Not checked | Local | Not stated | MIT; AGPL-3.0 | V |
| [nib (wangrui-uk)](https://github.com/wangrui-uk/nib), [nib (abgnydn)](https://github.com/abgnydn/nib), [aure](https://github.com/tiagocolombo/aure) | Open source | macOS | Early or limited coverage | 13 editable styles in the first | Cloud; local; local | Not stated | MIT | V |

**The Grammarly conflict is resolved: Vietnamese is officially listed.** [Grammarly's language page](https://www.grammarly.com/languages) names Vietnamese and says that red underlines (spelling and basic grammar) are free in all listed languages. Its [announcement, updated 2026-03-11](https://www.grammarly.com/blog/product/multilingual-support-in-additional-languages/), lists Vietnamese among 17 added languages and names the desktop app. Advanced suggestions are less clear: the language page limits them to six other languages, but a [support article](https://support.grammarly.com/hc/en-us/articles/39345737251469-Introducing-Multilingual-Suggestions) includes Vietnamese for finished sentences. No source gives the quality of the Vietnamese corrections.

### Hotkey: you ask for each fix

| Tool | Type | Platform | Coverage | Customization | Local or cloud | Vietnamese | Price or license | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [RewriteBar](https://rewritebar.com/) | Commercial | macOS | Selected text | Custom commands, own key | Both | Not confirmed | $29 once | V |
| [Kerlig](https://www.kerlig.com/) | Commercial | macOS | Selected text | Actions, tone, many models | Both | Not confirmed | $49 once | V |
| [WunderType](https://wundertype.com/) | Commercial | macOS | Selected text | One hotkey for each prompt | Both | Not confirmed | $8.99 once | V |
| [microFix](https://microai.jp/microfix) | Commercial | macOS | Last text, no selection | Dictionary, rules | Cloud | Claims any language | $24 or $48/year | V |
| [TextFix](https://textfix.jonathanhind.com/), [Fixkey](https://www.fixkey.ai/), [Brisktype](https://brisktype.com/) | Commercial | macOS | Selected text | Tone; prompts; snippets | Cloud; not stated; local | Not confirmed | $9 once; not confirmed; $39 once | V |
| [PowerToys Advanced Paste](https://learn.microsoft.com/windows/powertoys/advanced-paste) | Microsoft, open source | Windows | Clipboard text | **Editable prompt and system prompt**, own key | Both | Depends on the model | Free | V |
| [GenKey](https://www.gogenkey.com/) | Commercial | Windows | Vietnamese Input Method plus AI on a selection | Own prompts, settings for each app | Cloud AI | **Yes** | Free; VND 49,000/month | V |
| [WritingTools](https://github.com/theJayTea/WritingTools) | Open source | Windows, Linux, macOS | Copy and paste | **Editable prompt buttons**, many models | Both | Depends on the model | GPL-3.0 | S |
| [iris](https://github.com/imaxisXD/iris), [itzam](https://github.com/cafali-com/itzam) | Open source | macOS, Windows; itzam also Linux | Selected text | Not checked | Local | Not stated | GPL-3.0 | V |
| [ClipSlop](https://github.com/mekedron/ClipSlop), [GrammifyAI](https://github.com/harentius/GrammifyAI), [fettle](https://github.com/iyazerski/fettle) | Open source | macOS | Selected text | Prompt pipelines in ClipSlop | Both in ClipSlop; others not checked | Depends on the model | MIT | V |
| [Stet](https://github.com/AmrZriek/Stet), [SwiftSlate Desktop](https://github.com/Musheer360/SwiftSlate-Desktop) | Open source | Windows | Hotkey; trigger text | Not checked | Local; cloud | Not stated | GPL-3.0; MIT | V |
| [Altype](https://github.com/Cycatz/Altype) | Open source | Linux | Works with your current Input Method | Any LLM or script | Both | Depends on the model | MIT | V |

### Autocomplete: helps you type, does not repair by itself

| Tool | Type | Platform | Coverage and gaps | Customization | Local or cloud | Vietnamese | Price or license | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [Cotypist](https://cotypist.app/) | Commercial | macOS 14+ | Tab also fixes a typo; [Slack is partial, Google Docs needs setup](https://cotypist.app/compatibility) | **Writing instructions; instructions for each app in Pro** | Local | Not confirmed | [Free and paid](https://cotypist.app/pricing) | V |
| [Foretype](https://foretype.app/) | Commercial | macOS, Windows | Tab fixes typos; Windows has fewer features | **Instructions for each app** | Local | Not confirmed | Free; from $3/month | V |
| [TypeSeer](https://typeseer.com/windows/) | Commercial | Windows, macOS | Not Excel or VS Code | Off switch for each app | Local by default | Not confirmed | $3.99/month | V |
| [Lightkey](https://www.lightkey.io/), [Opsis](https://opsis.app/ai-autocomplete-windows) | Commercial | Windows; Opsis also Mac | Opsis skips terminals and code editors | App settings | Local; cloud | Not confirmed | Not confirmed | V |
| [KeyType](https://github.com/johnbean393/KeyType), [TabType](https://github.com/nilava/TabType), [GhostType](https://github.com/mk668a/GhostType), [shadowtype](https://github.com/dario-valles/shadowtype) | Open source | macOS | Next words only | Not checked | Local | Not stated | MIT | V |
| [opentypist](https://github.com/mekanismvibe/opentypist) | Open source | macOS, Windows | Next words only | Accept keys for each app | Local | Not stated | MIT | V |

### Phones already do part of this

Phone keyboards correct words automatically in most apps, because the system sends typing through the keyboard. AI grammar on phones is still mostly suggestion or one tap.

| Tool | Platform | Automatic | Grammar | Vietnamese | License |
| --- | --- | --- | --- | --- | --- |
| [iOS 27 proofreading](https://9to5mac.com/2026/12/08/apple-intelligence-has-20-brand-new-features-in-ios-27-heres-the-full-list/) | iPhone | No, suggestions | Yes | Not confirmed for proofreading | Built in |
| [Gboard](https://support.google.com/gboard/answer/7068415?hl=en&co=GENIE.Platform%3DAndroid) | Android | Words | One tap | Not in the [Writing Tools list](https://support.google.com/gboard/answer/16515540?hl=en) (X) | Free |
| [Grammarly keyboard](https://support.grammarly.com/hc/en-us/articles/360041391992-Manage-your-keyboard-settings-in-Grammarly-for-iPhone) | iPhone | Typos | Accept each fix | Not in its autocorrect list | Free and paid |
| [TypeFix keyboard](https://github.com/dsalehipour/TypeFix) | Android | Optional, after a pause | Not a stated goal | Not stated | MIT |
| [SwiftSlate](https://github.com/Musheer360/SwiftSlate) | Android | No, trigger text | Yes | Depends on the model | MIT |
| [FUTO Keyboard](https://github.com/futo-org/android-keyboard), [HeliBoard](https://github.com/HeliBorg/HeliBoard), [LeanType](https://github.com/LeanBitLab/LeanType) | Android | Words | Optional in LeanType | Not checked | Source available; GPL-3.0; GPL-3.0 |

## Customization and Vietnamese remove most candidates

**The most automatic tools have the weakest preferences.** Automatic tools let you add words, exclude apps and set a delay. Tools that wait for you let you write instructions. I found no tool that combines automatic correction with a prompt that you can edit in its settings.

| Preference | Best options found |
| --- | --- |
| "Keep my informal style" as a written rule | Refine, Off Grid AI Scribe, PowerToys, WritingTools |
| Different behavior in Slack and Mail | Charm (switches), Refine, Cotypist Pro and Foretype (instructions) |
| Choice of model or own key | TypeFix, Refine, Meboki, PowerToys, WritingTools |
| Never change these words | Charm, Typo (typoapp.ai), TypeFix, TextVN |

**Vietnamese has two separate problems.** The first is language support. The second is that a Vietnamese Input Method already changes your text: it watches keys, sends Backspace and types the marked letter. To type "đ", you press `d` twice, and the [Input Method deletes the first letter](https://github.com/tuyenvm/OpenKey/issues/37). A second tool that edits the same letters can break the word.

- The Gõ Nhanh guide [advises you to turn off macOS automatic correction](https://github.com/khaphanspace/gonhanh.org/blob/HEAD/docs/common-issues.md), because it can change text while you type.
- **Charm can leave other languages alone, but Vietnamese is not in [its list](https://www.theodorehq.com/charm).** Its effect on Vietnamese text is unknown, so test this before you keep it.
- I found no statement about Telex or VNI in killian-dunne/typo. ibus-llm-assist says that [Telex cannot use it yet](https://github.com/maximeallanic/ibus-llm-assist#limitations).
- A Vietnamese spelling model reports only [16.45% on real Telex key errors](https://huggingface.co/nrl-ai/vn-spell-correction-small). I infer that a wrong key sequence such as `dduwojc` needs Telex rules, not a neural model.

**TextVN avoids the conflict because one tool owns the keys.** Its [user guide](https://github.com/hunglinhpt/TextVN/blob/HEAD/docs/user-guide.md) describes three modes: off, suggest only (the default), and "Tự sửa lỗi an toàn" (fix safe errors automatically). The third mode fixes certain errors at the end of a sentence, and gives you 5 seconds to undo. The macOS [settings code](https://github.com/hunglinhpt/TextVN/blob/65ddbdd/adapters/macos-app/Sources/TextVNAppLib/SettingsView.swift) contains this mode. For our example, its rules cover the lowercase `i`, but I found no rule for `has went`. The macOS build is not notarized, and its latest releases are marked as pre-releases.

## Writing into other apps is harder than running the model

**1. Each app exposes text differently.** Google Docs does not expose enough text unless you [turn on its accessibility mode](https://cotypist.app/compatibility). Cotypist's list also marks Ghostty, Warp and Zed as unsupported. Harper needs [special code for Discord](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/mac_broker/text_handler/discord.rs), because a direct write changes the visible text but not the real draft.

**2. macOS 27.3 makes permission harder to get.** The [release notes](https://developer.apple.com/documentation/macos-release-notes/macos-27_3-release-notes) split the old permission into "System & App Protection Override" and "Accessibility". Existing permissions stay. Apple warns that full access lets an app [capture every keystroke](https://support.apple.com/en-us/149699). Superhuman Go needs the [full override](https://support.grammarly.com/hc/en-us/articles/44208889475213-Why-does-Superhuman-Go-for-Mac-need-access-to-accessibility-features) on 27.3. This Mac reports Darwin 25.6.0 (macOS 26), so the change does not affect it yet, and Apple's macOS 27 proofreading is not available on it.

**3. LLMs change too much.** On the BEA-2019 test, a [2026 paper](https://arxiv.org/abs/2609.10810) reports 53% precision for Gemini 3.1 Pro with a plain prompt, and 82% with an optimized prompt. At 82%, about one edit in five does not match the reference. Some of those edits are acceptable, but silent correction hides the bad ones. The test uses learner essays, not chat or mixed Vietnamese and English.

**4. A strict guard can also block good fixes.** ibus-llm-assist refuses an edit that [changes more than about 30% of the characters, or adds or drops a word](https://github.com/maximeallanic/ibus-llm-assist/blob/602facd/llm_assist/correction.py). By that rule, `i has went there` to `I went there` is refused, because one word is removed.

**Speed is not the main limit.** Grammarly reports about [210 tokens per second](https://www.grammarly.com/blog/engineering/efficient-on-device-writing-assistance/) for a model of about 1 billion parameters on an M2 Mac.

### User demand is real, but the evidence is thin

The comments found are few, mostly from Hacker News, and mostly from technical users. They show that opinions exist, not how common they are.

- **For automatic fixes:** one person asked for [open source autocorrect in macOS browsers and Electron apps](https://news.ycombinator.com/item?id=37191459). Another asked for a sentence fixer that ["runs without a shortcut key"](https://news.ycombinator.com/item?id=39225701), with dyslexic students in mind.
- **Against silent changes:** one user dislikes it when typed text ["magically changes"](https://news.ycombinator.com/item?id=37545123). Another says that autocorrect gets worse [with each language you add](https://news.ycombinator.com/item?id=15999003).
- **On style and trust:** a former Grammarly customer says that LLM suggestions [removed their personal style](https://news.ycombinator.com/item?id=41576798). Another commenter calls Grammarly [a keylogger](https://news.ycombinator.com/item?id=45751843); that is an opinion, not a finding.

I found no comments from Vietnamese users on desktop correction, and no survey or usage data.

## Use first, fork second, build last

| Option | Choose it when | First step | Main risk |
| --- | --- | --- | --- |
| **Use** | You want results this week | Refine for grammar, TextVN for Vietnamese | Two tools in the same text; you still press Tab |
| **Fork** | You need silent LLM fixes with your own prompt | dsalehipour/TypeFix | Backspace and paste can conflict with Telex |
| **Build** | You want one tool for Vietnamese and English | Extend an open source Input Method | Most work; GPL if you start from TextVN |

**Use: test these sentences for one week.** Use the same set in Slack, a browser, Mail and your code editor:

1. `i has went there` (grammar)
2. `teh meeting is tomorow` (typos)
3. `anh check giúp em cái report nhé` (mixed language; must not change)
4. `Tôi muốn bổ xung thêm` (Vietnamese spelling; expect `bổ sung`)

**Fork: start from TypeFix if you want custom instructions.** It is MIT, runs on macOS 14 or later, and already supports Anthropic, OpenAI, Ollama and Apple MLX. Its behavior comes from [one system prompt](https://github.com/dsalehipour/TypeFix/blob/04975b7/Sources/TypeFix/CorrectionSupport.swift), so a prompt field is a small change. Then add rules for each app, a check that waits for the Input Method, and an edit guard like the one in ibus-llm-assist. The alternative is killian-dunne/typo. It reads existing text and has a more careful write path, but its code [accepts only changes that look like finger slips](https://github.com/killian-dunne/typo/blob/dabaf0e/docs/how-it-works.md), so grammar needs a deeper change. Do not fork WinAutocorrect, LocalAutocorrect or Backspace Bro unless the author adds a license.

**Build: separate certain fixes from uncertain fixes.** This design is my inference. Nobody has tested it.

```mermaid
flowchart TD
    A["Input Method finishes the word"] --> B["Sentence ends or you pause"]
    B --> C{"Password, terminal, code or blocked app?"}
    C -- Yes --> X["Do nothing"]
    C -- No --> D["Detect the language of each phrase"]
    D --> E{"How certain is the fix?"}
    E -- "Certain: teh, bổ xung" --> F["Apply automatically, one-key undo"]
    E -- "Probable: has went" --> G["Underline, Tab to accept"]
    E -- "Style or tone" --> H["Only on a hotkey, with your prompt"]
    F --> I{"Same app, focus and text?"}
    G --> I
    H --> I
    I -- No --> X
    I -- Yes --> J["Write the smallest change"]
```

## Conclusion

The gap is real but narrow. Each part of the request exists today, in different tools: Charm has the automatic part, Refine has the preferences, and TextVN has the Vietnamese keyboard position. The part I did not find is the combination, above all for a person who mixes Vietnamese and English. That gap is a better project idea than "Grammarly for the whole computer", because Apple now gives basic proofreading free with macOS 27.

Question the word "all" in "fix all of my typing". A tool that silently fixes everything also silently changes some correct text. Silent fixes for certain errors, plus one key for the rest, probably gives you most of the value. **Next step: install Refine, run the four test sentences, and write down which fixes you wanted without the Tab key.** That list tells you if a fork is necessary.
