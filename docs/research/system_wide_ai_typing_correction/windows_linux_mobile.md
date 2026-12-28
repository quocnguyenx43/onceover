# System-Wide Typing Correction: Windows, Linux, ChromeOS, iOS, Android and Cross-Platform Desktop (state at 2026-12-28)

Reading guide. Modes: **A** automatic replacement, **B** underline or popup that the user accepts, **C** hotkey or tap on demand, **D** ghost-text autocomplete, **E** voice dictation.
Evidence tags: **[V]** vendor claim; **[I]** independently reported (press, hands-on review); **[V-search]** seen only in a search excerpt of the page, because a direct fetch failed or was not made. No product was installed or run. Nearly all coverage claims ("every app") are vendor claims. Page facts were read through an automated page summary, so check exact wording before quoting.
Open source tools and macOS-only tools belong to other researchers and are only named as leads.

## 1. Which products truly do mode A (automatic, no keypress) across all apps?

### Takeaway
On Windows, three commercial or freeware third-party products claim real mode A: **Typo**, **AutoCorrect PC** and **PhraseExpress**. All three are described as word- or typo-level correctors, and no commercial desktop product was found that silently rewrites whole sentences with an LLM at a pause. Neither newer product (Typo, AutoCorrect PC) has a substantive independent review.

### Cited Findings

**Typo (typoapp.ai)**: main mode A; extra: AI prompt shortener
- Checks each word when Space is pressed and fixes it without a hotkey; Backspace right after a fix undoes it [V] — [Typo](https://typoapp.ai/en/)
- Platforms: Windows 10/11 64-bit, macOS 12+, Chrome and Firefox extensions, free Android keyboard beta (English and Swedish); iPhone "coming soon" [V] — [Typo](https://typoapp.ai/en/)
- Never acts in password fields, password managers, terminals or code editors. No user-configurable per-app rules are described [V] — [Typo](https://typoapp.ai/en/)
- Spelling runs locally. Learning mode shares only the fixes that Typo made [V] — [Typo](https://typoapp.ai/en/)
- Full correction in 11 languages. **Vietnamese is only an experimental "starter pack"** [V] — [Typo](https://typoapp.ai/en/)
- Customization: own vocabulary, protected words, imported dictionaries (Word, Chrome, Edge, .dic, .txt). No custom instructions or model choice described [V] — [Typo](https://typoapp.ai/en/)
- EUR 5.90/month or EUR 49/year; Business EUR 69/seat/year. Free: 500 starter credits [V] — [Typo](https://typoapp.ai/en/); a launch listing instead says 500 fixes a month for the first 3 months, and shows no reviews yet — [launch.ignlab.net listing](https://launch.ignlab.net/t/typo)
- Alive: page updated 9 Nov 2026 — [Typo](https://typoapp.ai/en/)

**AutoCorrect PC (autocorrectforpc.com)**: main mode A; extras D (Tab prediction), B/C grammar and AI rewriting, E
- "Misspelled words are corrected automatically as you type — in any app, any text field" [V] — [AutoCorrect PC](https://www.autocorrectforpc.com/)
- Windows 10/11 only; Mac "coming soon" [V] — [AutoCorrect PC](https://www.autocorrectforpc.com/)
- Core processing local and offline; optional cloud sync of dictionary and preferences, off by default [V] — [AutoCorrect PC](https://www.autocorrectforpc.com/)
- 25+ languages; the eight named do not include Vietnamese [V] — [AutoCorrect PC](https://www.autocorrectforpc.com/)
- Customization: custom words, text expansions, hotkeys — [AutoCorrect PC](https://www.autocorrectforpc.com/); manual app exclusions, manual brand-casing rules — [Pricing](https://www.autocorrectforpc.com/pricing)
- USD 19.99/year or USD 39.99 lifetime, up to 5 PCs; 14-day Pro trial, then a Free plan [V] — [Pricing](https://www.autocorrectforpc.com/pricing). Also USD 29 lifetime on AppSumo, where the page shows 1 review and 7 bought — [AppSumo](https://appsumo.com/products/autocorrect-pc/)
- Alive: Show HN post on 12 Aug 2026 with one comment — [HN Showcase](https://hnshowcase.com/post/49276049/autocorrect-pc-autocorrect-predictive-text-ai-writing-for-wi)
- The WireTensors "review" is not hands-on: it says it was drafted with AI from official sources — [WireTensors](https://wiretensors.ai/tools/autocorrect-pc/)
- The many "best autocorrect 2026" posts on autocorrectforpc.com are self-reviews by this vendor — [example](https://www.autocorrectforpc.com/blog/best-autocorrect-software-for-windows-2026-what-actually-works)

**PhraseExpress (Bartels Media)**: main mode A for known typos; primarily a text expander
- Corrects spelling in any program; TypoLearn learns personal misspellings, then fixes them silently; can reuse the MS Word AutoCorrect list [V] — [PhraseExpress](https://phraseexpress.com/features/spelling-correction)
- Windows, Mac and iOS editions [V] — [PhraseExpress](https://phraseexpress.com/features/spelling-correction)
- Three editions, all lifetime licences with 12 months of updates; "AI Support" is Enterprise only. The page text gave no prices [V] — [Shop](https://www.phraseexpress.com/shop/)
- Alive: Windows version 18.0.84 dated 9 Oct 2026, and 18.0.86 on a mirror [V-search] — [Softpedia](https://www.softpedia.com/get/Office-tools/Clipboard/PhraseExpress.shtml)

**Windows 11 built-in**: mode A toggle ("Autocorrect misspelled words"); extra: suggestions popup
- Settings has separate toggles for text suggestions on the physical keyboard, multilingual suggestions, autocorrect and highlighting [V-search] — [AllThings.How](https://allthings.how/how-to-enable-or-disable-autocorrect-and-text-suggestions-in-windows-11)
- Microsoft names Teams, Word, Outlook and web browsers for text suggestions; accept with a click, or Up arrow then Enter — [Microsoft Support](https://support.microsoft.com/en-US/accessibility/windows/enable-text-suggestions-in-windows)
- Autocorrect scope is disputed. One guide says it reaches only apps that use the Windows Spell Checking API [V-search] — [TechBloat](https://www.techbloat.com/how-to-autocorrect-spellings-in-windows-11-and-10.html); Thurrott says the autocorrect option relates to the touch keyboard [V-search] — [Thurrott](https://www.thurrott.com/books/windows-11-field-guide/hardware-windows-11-field-guide/277060/keyboards-mice-and-touchpads)

**ChromeOS built-in**: mode A for spelling
- Autocorrect works with physical and on-screen keyboards for Latin languages; a toggle is in input settings [V-search] — [Google Chromebook Help](https://support.google.com/chromebook/answer/1047364?hl=en)
- "Help me write" (Chromebook Plus only) is mode C through right-click, and is missing in apps with a custom right-click menu [V-search] — [Google](https://support.google.com/chromebook/answer/16353628)

**Vietnamese input methods on Windows** (relevant because they already sit in the typing path of every app)
- **Gau** (freeware): mode A for common Vietnamese typing mistakes, restores English words, has a personal dictionary, per-app blocking and per-app language memory. Version 0.98.4 released 23 Dec 2026; macOS and Windows, iOS closed beta [V] — [Gau changelog](https://gau.io.vn/changelog)
- **GenKey**: mode A only to restore English words. AI spelling, diacritic and grammar correction is mode C on selected text with a side-by-side preview. Windows 10+; free plan 30 AI uses/month; Pro VND 49,000/month or 399,000/year with custom prompts, bring-your-own key (OpenAI, Claude, Gemini) and per-app settings [V] — [GenKey](https://www.gogenkey.com/)

### Inferences
- Mode A desktop products keep to single words, local processing and Backspace undo. This is the phone autocorrect pattern. The likely reason is that a wrong silent sentence rewrite costs the user more than a missed error.
- The user's exact wish (silent, LLM-quality, sentence-level, every app, custom instructions) was not found as a commercial Windows product. Typo and AutoCorrect PC are the nearest on automation; the mode C and D tools are the nearest on customization.
- AutoCorrect PC and Typo have very little outside validation. Treat "every app" as untested.

### Gaps
- No independent accuracy, latency or app-coverage test was found for Typo, AutoCorrect PC or current PhraseExpress.
- No authoritative Microsoft list of apps where physical-keyboard autocorrect works was found.
- Leads for the open source researcher (all from GitHub, not evaluated here): [Typen](https://github.com/TypenApp/typen), [TapCorrect](https://github.com/tapcorrect/TapCorrect), [AutoFixer](https://github.com/MatthewJunkins445/autofixer), [WinAutocorrect](https://github.com/Mimezu/WinAutocorrect), [Loafyy95/autocorrect](https://github.com/Loafyy95/autocorrect) (local LLM), [LynkKey](https://github.com/waynedevvn/LynkKey) (Vietnamese plus AI), [ibus-llm-assist](https://github.com/maximeallanic/ibus-llm-assist) (corrects each finished sentence on GNOME Wayland).

## 2. Which products detect live and let the user accept each fix (mode B)?

### Takeaway
This is the mature commercial category. Grammarly has the broadest claimed coverage and explicitly lists Vietnamese. LanguageTool, QuillBot, Sapling and ProWritingAid are alternatives with narrower or vaguer coverage lists.

### Cited Findings

**Grammarly for Windows / Superhuman Go**: main mode B; extra C (rewrites, chat, agents)
- Active, not discontinued. The parent company renamed itself Superhuman in October 2025 and launched the Superhuman Go assistant; Grammarly remains a product [I] — [AlternativeTo News](https://alternativeto.net/news/2025/10/grammarly-s-parent-company-rebrands-as-superhuman-and-launches-a-new-ai-assistant)
- Both apps are offered side by side, but only one can be active at a time on Windows or Mac [V-search] — [Superhuman Help](https://help.superhuman.com/hc/en-us/articles/49000721308173-Install-standalone-Grammarly-apps)
- Go underlines content for review; the user accepts, edits or ignores. Custom agents through an agent builder; connectors need a paid plan [V] — [Superhuman Go app guide](https://support.grammarly.com/hc/en-us/articles/47423900529933-Superhuman-Go-app-guide)
- Claims "1 million+ apps and programs"; Windows 10 or newer; free tier [V] — [Grammarly for Windows](https://www.grammarly.com/desktop/windows)
- A floating widget sits beside text fields and it works in "most" apps. Paid users can turn suggestion groups on or off [V] — [User guide](https://support.grammarly.com/hc/en-us/articles/4412816078349-Grammarly-for-Windows-and-Grammarly-for-Mac-user-guide)
- Users can block chosen apps through a block list [V-search] — [Where Grammarly works](https://support.grammarly.com/hc/en-us/articles/4406998780813-How-to-choose-where-Grammarly-for-Windows-and-Mac-works); the user guide describes the block list for Mac only, so the Windows controls are unclear
- Free red-underline spelling and basic grammar in 23 languages, **including Vietnamese** [V] — [Grammarly languages](https://www.grammarly.com/languages)
- On **iPhone**, the Grammarly keyboard has true mode A Auto-Correction with Backspace undo — [Grammarly Support](https://support.grammarly.com/hc/en-us/articles/360041391992-Manage-your-keyboard-settings-in-Grammarly-for-iPhone)

**LanguageTool for Windows**: B
- Errors are underlined where the user writes; click to apply. Outlook is named, and wider app support is still in progress [V] — [LanguageTool](https://languagetool.org/windows-desktop); Notepad is also named [V-search] — [LanguageTool blog](https://languagetool.org/insights/post/product-windows-app)
- "Over thirty languages"; Vietnamese is not named on the page. Account rules and dictionary sync into the app [V] — [LanguageTool](https://languagetool.org/windows-desktop)

**QuillBot for Windows**: B through a widget; extra C paraphrase
- Widget in Word, Slack, WhatsApp, Outlook, Notepad, WordPad and more; can be paused or disabled per app [V-search] — [QuillBot](https://quillbot.com/app/windows), [Help](https://help.quillbot.com/hc/en-us/articles/39331227483031-What-are-the-benefits-of-QuillBot-for-Windows)

**Sapling for Windows**: B; extras D and C (Alt+J rephrase)
- Runs in the background; names Outlook, Word, Teams and Slack; Windows 10/11; version 0.6.18; "updated for 2026"; autocomplete and tone need a paid plan; snippets and per-feature toggles [V] — [Sapling](https://sapling.ai/desktop/windows)

**ProWritingAid Desktop Everywhere**: B, aimed at long-form writing
- Real-time suggestions plus 25+ reports; names Word, Scrivener, Vellum and Notion among others; Windows 10 1903+ or macOS 11+; account needed [V] — [ProWritingAid](https://prowritingaid.com/download/desktop)
- Lifetime Premium USD 399, Premium Pro USD 699, as reported by a competitor — [PromptDC](https://promptdc.com/blog/pay-once-ai-writing-tools-2026)

**Off Grid AI Desktop Pro, "Scribe"** (Linux build): B on X11, C on Wayland
- The only commercial Linux option found. Live underlines in other apps need X11; on Wayland it is a Ctrl+Alt+Space hotkey. Checks run locally. Skips terminals, code editors, spreadsheets and search fields [V] — [Off Grid AI, 16 Nov 2026](https://getoffgridai.co/articles/how-to-check-grammar-and-spelling-in-every-app-on-linux-in-2026-private-on-device/)
- Strong customization: a Markdown style guide steers every rewrite, and it learns from rejected fixes. USD 39.99 once (promotion) or USD 7.99/month, up to 5 devices [V] — [same source](https://getoffgridai.co/articles/how-to-check-grammar-and-spelling-in-every-app-on-linux-in-2026-private-on-device/)

**Not truly system-wide**
- **Microsoft Editor**: browser extensions for Edge and Chrome were **retired 31 Oct 2025**; the function moved into Edge proofing tools — [Microsoft Support](https://support.microsoft.com/en-us/topic/microsoft-editor-browser-extension-retirement-0d16db95-2a51-4c7a-85d6-85f19ce24b83), [MC1144651](https://mc.merill.net/message/MC1144651)
- **Trinka** for Windows: labelled Beta, limited to Word and Outlook, with others "coming soon" [V-search] — [Trinka](https://trinka.ai/windows-desktop-app)
- **Wordtune**: no official desktop app found; a review calls it browser-first [V-search] — [Setapp](https://setapp.com/app-reviews/best-wordtune-alternatives-for-mac)
- **Antidote 12**: live underlines work in the browser; desktop apps connect through the Connectix utility, with over 90 integrations rather than any text field [V-search] — [Live Correction](https://www.antidote.info/en/documentation/user-guide/live-correction), [Overview](https://antidote.info/en/blog/news/the-new-antidote-feature-overview)
- **WhiteSmoke**: site is live and offers Premium for Windows and Mac; only Word and Outlook are named [V] — [WhiteSmoke](https://www.whitesmoke.com/)

### Inferences
- Mode B vendors sell "works in most apps", but support pages name a short list. The honest reading is per-app compatibility, not universal compatibility.
- For Vietnamese on Windows with live detection, Grammarly is the only mainstream product in this set with an explicit Vietnamese listing.

### Gaps
- No official statement that Grammarly for Windows can apply corrections automatically was found. Third-party blogs hint at a toggle, but the evidence is weak.
- Current prices for Grammarly Pro, LanguageTool Premium, QuillBot and Sapling: not found on the pages read.
- QuillBot and Superhuman help pages refused direct fetches (HTTP 403), so those facts rest on search excerpts.

## 3. Which products work on a hotkey (mode C), and are they the most customizable?

### Takeaway
Mode C gives the best control: custom prompts, own API key and model choice. PowerToys Advanced Paste is the strongest free Windows option because it supports local models and an editable correction prompt.

### Cited Findings
- **PowerToys Advanced Paste** (Microsoft, free; open source): built-in "Fix spelling and grammar" action with its own shortcut, model, prompt and system prompt, plus a Coaching mode that explains changes. Providers: OpenAI, Azure OpenAI, Mistral, Google, Azure AI Inference, Foundry Local, Ollama, Phi Silica. It works on the clipboard; "Use selected text for all hotkeys" is off by default. Docs updated 17 Nov 2026 — [Microsoft Learn](https://learn.microsoft.com/windows/powertoys/advanced-paste)
- A news post reports that Phi Silica removal was scheduled for November 2026, while the docs above still list it [V-search] — [Windows Forum](https://windowsforum.com/windows-news.4/powertoys-v0-101-adds-phi-silica-local-ai-to-advanced-paste.442207/)
- **Windows writing assistance** (Microsoft 365 Copilot): announced at Ignite in November 2025 as preview, able to run offline on Copilot+ PCs [V-search] — [Microsoft Tech Community](https://techcommunity.microsoft.com/blog/windows-itpro-blog/evolving-windows-new-copilot-and-ai-experiences-at-ignite-2025/4469466); a test build showed a popup on text fields, limited to Copilot+ PCs at that time [I, search excerpt] — [Windows Latest](https://www.windowslatest.com/2025/11/21/windows-11-tests-microsoft-365-copilot-button-in-file-explorer-and-universal-writing-assistant/). In May 2026 it was still described as coming in a mid-2026 update [I, search excerpt] — [Windows Latest](https://www.windowslatest.com/2026/05/27/microsoft-confirms-ask-copilot-is-coming-to-the-windows-11-taskbar-in-mid-2026/)
- **Click to Do**: rewrite and summarize actions on on-screen text, Copilot+ PCs only [V-search] — [Windows Forum guide](https://windowsforum.com/tutorials/how-to-use-click-to-do-on-windows-11-copilot-pcs-ocr-image-actions-privacy-and-fixes.447763/)
- **DeepL for Windows**: improves text from any app with Ctrl+Win+C or a floating icon [V-search] — [DeepL Support](https://support.deepl.com/hc/en-us/articles/360020613059-Use-DeepL-shortcuts-for-desktop-apps). Vietnamese was added to Quick **Translate** in 25.9.2; Vietnamese for Write was not found [V-search] — [Change log](https://appdownload.deepl.com/windows/0install/release-notes.html)
- **Ginger for Windows**: corrects text from any application "in just one click"; free download with premium; site carries a 2026 copyright [V] — [Ginger](https://www.gingersoftware.com/)
- **AI Rewrite Anywhere** (indie, Windows only): Ctrl+Shift+R rewrites the selection with Gemini, OpenAI or Claude; USD 19 lifetime [V-search] — [AI Rewrite Anywhere](https://rewriteanywhere.nishantmunjal.com/)
- **PromptDC Desktop** (Windows, macOS): rewrites selected text in place with selectable profiles; USD 9/month, or from USD 69 lifetime with own key; no free tier [V] — [PromptDC](https://promptdc.com/blog/pay-once-ai-writing-tools-2026)
- **CleverType desktop** (Windows, Mac) and phone keyboards: one-tap grammar fix, custom prompts and custom tones [V] — [CleverType](https://www.clevertype.co/)
- **WordWeb** is **not a corrector**: a one-click dictionary and thesaurus for any Windows program, Pro version 10.62 [V] — [WordWeb](https://wordweb.info/)
- **Rewrait**: a search result called it Mac and Windows, but its own site lists macOS only, so it is out of scope — [Rewrait](https://rewrait.com/)

### Inferences
- A practical setup today joins two layers: a mode A word corrector for speed and a mode C LLM hotkey for sentence quality. No single commercial Windows product found does both well with custom instructions and a bring-your-own key.

### Gaps
- General availability of Windows writing assistance in December 2026: **not confirmed** by any source found.
- Many Windows hotkey tools found on GitHub (TextFix, Sparkpen, FixKey, GrammarHotkey) belong to the open source researcher.

## 4. Which ghost-text (D) and voice (E) tools are related?

### Takeaway
D tools now overlap with correction: TypeSeer, Foretype and Lightkey also fix typos, but the user must press Tab.

### Cited Findings
- **TypeSeer for Windows**: D, with typo fixes shown in orange and applied by one Tab; optional "Word fix" for real-word errors. Per-app off switch. Not supported: Excel, VS Code, file rename, windows running as administrator. Local by default, optional cloud. Uses the Windows spelling languages. USD 3.99/month, 34.99/year or 59.99 once (sale) [V] — [TypeSeer](https://typeseer.com/windows/)
- **Foretype**: D plus Tab-to-fix typos; local, own GGUF model, **per-app instructions** and per-domain settings. macOS is stable; Windows has an unsigned installer and features still in testing; Linux has no public download [V] — [Foretype](https://foretype.app/)
- **Lightkey**: D plus Tab-to-accept spelling, 80+ languages, local; other apps can be added in settings; 2026 copyright; 30-day trial [V] — [Lightkey](https://www.lightkey.io/). An older aggregator price of USD 39.95/year is unverified — [GetApp](https://www.getapp.com/all-software/a/lightkey/)
- **Opsis**: D, cloud, Windows and Mac, version 0.4.4 (page updated 19 Nov 2026); excludes code editors and terminals; states that Windows apps expose text differently, so behaviour varies [V] — [Opsis](https://opsis.app/ai-autocomplete-windows)
- **Wispr Flow** (E): Windows, Mac, iPhone, Android; AI cleanup; cloud only; Pro USD 15/month or USD 144/year, free tier; claims 100+ languages [V-search] — [Wispr Flow pricing](https://wisprflow.ai/pricing)
- **Gboard Rambler** (E): Gemini dictation cleanup announced 12 May 2026, rolling out first to select Google and Samsung phones [I] — [TechCrunch](https://techcrunch.com/2026/05/12/google-adds-gemini-powered-dictation-to-gboard-which-could-be-bad-news-for-dictation-startups/)

### Gaps
- Vietnamese is not explicitly confirmed for any product in this section.

## 5. What do phones offer, and what do they have that desktop tools lack?

### Takeaway
Phone keyboards do mode A for words in nearly every app, because the operating system routes typing through them. AI grammar on phones is still mostly mode B or C: even iOS 27 suggests changes rather than silently rewriting.

### Cited Findings

**iOS 27 / Apple Intelligence**: B for grammar, A for keyboard autocorrect, C for Writing Tools
- New **automatic proofreading** surfaces spelling and grammar suggestions as users type across the system [I] — [MacRumors, 8 Jun 2026](https://www.macrumors.com/2026/06/08/apple-intelligence-gains-smarter-writing-tools/)
- Confirmed as shipped: "Automatic proofreading (systemwide)" is in the December feature list [I] — [9to5Mac, 8 Dec 2026](https://9to5mac.com/2026/12/08/apple-intelligence-has-20-brand-new-features-in-ios-27-heres-the-full-list/). Word replacements and grammar are underlined in blue, and it can be disabled [I, search excerpt] (9to5Mac, search excerpt, exact article URL not captured); a hands-on macOS 27 review says it works well [I, search excerpt] — [MacStories](https://www.macstories.net/stories/macos-27-the-macstories-review/9/)
- Conflict: MobilityArena said the inline Grammarly-style form was never confirmed and did not appear to ship [V-search] — [MobilityArena](https://mobilityarena.com/ios-27-brings-a-grammarly-style-upgrade-for-your-iphone-keyboard/). The later 9to5Mac and MacStories reports outweigh it.
- Apple Intelligence supports **Vietnamese**; needs iPhone 15 Pro or any iPhone 16 or later. On-demand Writing Tools and "Compose" accept described changes — [Apple Support](https://support.apple.com/guide/iphone/writing-tools-write-improve-summarize-iph6f08da1d2/ios). QuickType autocorrection lists Vietnamese (Telex) [V-search] — [Apple feature availability](https://www.apple.com/ios/feature-availability/)

**Gboard**: A for words; C for Proofread and Writing Tools
- Words may be corrected while typing, with Backspace to reverse; a personal dictionary exists. "Fix it" corrects typos, grammar and punctuation in one tap, and this page limits it to US English — [Gboard Help](https://support.google.com/gboard/answer/7068415?hl=en&co=GENIE.Platform%3DAndroid)
- Writing Tools list English, Chinese (Simplified), French, German, Italian, Japanese, Korean, Portuguese and Spanish; **no Vietnamese** [V-search] — [Gboard writing tools](https://support.google.com/gboard/answer/16515540?hl=en)
- Writing Tools run on-device and need Gemini Nano v2 or higher [I, search excerpt] — [Android Authority](https://www.androidauthority.com/gboard-writing-tools-other-android-phones-3593589/)

**Samsung Keyboard / Galaxy AI**: A for words; C for grammar
- Tap the assist icon, then "Spelling and grammar" or "Writing style". Page updated 2 Apr 2026 — [Samsung Canada](https://www.samsung.com/ca/support/mobile-devices/enhance-your-messages-with-writing-assist-on-your-samsung-galaxy/)
- Vietnamese is unclear: a search excerpt places it in a Samsung Canada list, but a direct read ties that page's list to Suggested replies. The [UK page](https://www.samsung.com/uk/support/mobile-devices/how-to-use-writing-assist/) lists ten European languages without Vietnamese [V-search]

**SwiftKey**: A for words
- Alive on Android and iOS, but **Copilot and Compose were removed** — [Microsoft FAQ](https://support.microsoft.com/topic/faqs-for-copilot-changes-in-swiftkey-c02289e6-c5b3-401c-af8d-f6c88409a2d2). SwiftKey accounts were retired in 2026 in favour of Microsoft accounts [I] — [Windows Central](https://www.windowscentral.com/software-apps/swiftkey-will-soon-require-a-microsoft-account-data-to-be-moved-to-onedrive)

**AI keyboard apps**
- **Grammarly keyboard (iPhone)**: A for typos, B/C for the rest; autocorrect also in Spanish, German, French, Italian and Portuguese; personal dictionary — [Grammarly Support](https://support.grammarly.com/hc/en-us/articles/360041391992-Manage-your-keyboard-settings-in-Grammarly-for-iPhone)
- **CleverType**: C; most customizable of those checked, with user-written assistants — [CleverType](https://www.clevertype.co/). No bring-your-own-key support was found.

**Structural facts**
- An iOS keyboard uses a system proxy that can insert and delete text and read text near the cursor, in any app. Limits: the system replaces it in secure fields, network access needs "Allow Full Access", and memory is capped [V-search] — [Apple: Custom Keyboard](https://developer.apple.com/library/archive/documentation/General/Conceptual/ExtensibilityPG/CustomKeyboard.html), [Open access](https://developer.apple.com/documentation/uikit/configuring-open-access-for-a-custom-keyboard)
- Desktop tools have uneven access. Windows apps expose text differently — [Opsis](https://opsis.app/ai-autocomplete-windows); normal tools cannot reach administrator windows — [TypeSeer](https://typeseer.com/windows/); Wayland blocks drawing underlines over other apps — [Off Grid AI](https://getoffgridai.co/articles/how-to-check-grammar-and-spelling-in-every-app-on-linux-in-2026-private-on-device/)

### Inferences

| Need | Phone keyboard | Typical desktop tool |
| --- | --- | --- |
| Path to text | One official input channel for all apps | Keyboard hook, accessibility API or clipboard, per app |
| See nearby text | Official proxy, limited context | Depends on what each app exposes |
| Replace text | Official insert and delete calls | Simulated keys or paste, which can break undo or formatting |
| Show suggestions | Own strip above the keys | Overlay that must find the caret |
| Main limit | Secure fields, memory, network permission | Admin windows, terminals, code editors, Wayland |

- The closest desktop equivalent of a phone keyboard is an **input method** (Windows text service, or IBus on Linux). Vietnamese input methods such as Gau and GenKey already hold that position. This is a plausible architecture for a product that must work in every app.
- The first-party trend is a risk for independent products: iOS 27 ships system-wide proofreading, and Microsoft has announced a Windows equivalent.

### Gaps
- Which languages iOS 27 *automatic* proofreading covers, including Vietnamese: not found. The Vietnamese listing is for Apple Intelligence and Writing Tools in general.
- Whether third-party iOS apps get automatic proofreading without changes: not found.
- One UI 8.5 or 9 documentation for the Samsung grammar tool: not found.
