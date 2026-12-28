# System-wide real-time text correction: how software reads and writes text, and what limits it (December 2026)

Evidence labels used on each claim:

- **[Documented]** = vendor or platform documentation, a vendor help page, a paper, or source code read directly.
- **[Observed]** = a user issue, forum post or maintainer comment. One report is not proof of a general failure.
- **[Search summary]** = seen only in a search result summary; the page itself was not opened or could not be opened. Treat as weaker.
- **[Inference]** = the researcher's own conclusion.

Most web pages were read through a summarising fetch tool, so check a quotation at its link before you print it. Harper and OpenKey code and issue text, the arXiv 2609.10810 PDF, the Microsoft `SendInput` page and the macOS 27.3 release notes were read as raw text. Nothing was installed or run.

## 1. macOS: what can each API read and write, and what blocks it?

### Takeaway
No single macOS API reads and writes text correctly in all apps. The Accessibility API gives the best context but fails or damages text in some Electron, custom-rendered and canvas apps; keystroke injection works widely but is blind and has ordering races. macOS 27.3 (December 2026) also made the permission much harder to grant for new installs.

### Summary table (synthesis; sources are in the findings below)

| Method | Reads | Writes | Main limits |
| --- | --- | --- | --- |
| Accessibility API (AXUIElement) | Field text, selection, text position on screen | Whole value, or selected text | App must expose its text. Whole-value writes can destroy formatting or bypass the app's own document model |
| CGEventTap + CGEventPost | Keystrokes only, not the existing text | Backspaces and Unicode text | Blind to context, ordering races, stopped by Secure Event Input |
| Input Method Kit | Its own composition; surrounding text only if the client app cooperates | `insertText` with a replacement range | User must select it as the input source, so it competes with a Vietnamese input method |
| NSSpellServer | Text that the host app sends for checking | Nothing directly; it returns results to the host app | Only apps that use NSSpellChecker; reports say grammar is not requested |
| Clipboard and paste | Selected text (after Cmd+C) | Replaces the selection (Cmd+V) | On demand only in practice; uses the clipboard and needs event-posting permission |

### Cited Findings

**Permissions: the macOS 27.3 change (most important recent fact)**
- [Documented] macOS 27.3 splits "Device Control and Data Access" into two settings: "System & App Protection Override" and "Accessibility". Users can limit an app to specific apps, make it ask every time, and see an indicator when an app controls another app. "All app permissions previously granted by users remain in effect." — [Apple macOS 27.3 release notes](https://developer.apple.com/documentation/macos-release-notes/macos-27_3-release-notes)
- [Documented] Apps that provide assistive technologies "can request entitlements" to keep the earlier experience for new installs. "Currently, known apps aren't affected and will keep the same experience without an entitlement. Additional entitlement details will be available soon." — [Apple macOS 27.3 release notes](https://developer.apple.com/documentation/macos-release-notes/macos-27_3-release-notes)
- [Documented] Apple tells users that a full bypass lets an app access all of their data, see every window, and "capture every keystroke". The user confirms the listed actions and enters a password. — [Apple Support 149699](https://support.apple.com/en-us/149699)
- [Documented] Superhuman Go for Mac (the Grammarly company's app) needs the full "Override System Protections" grant on 27.3 or later. It does not support "Choose Apps"; if the user picks that option, the app does not work. Permissions granted before the 27.3 update carry over. — [Grammarly Support](https://support.grammarly.com/hc/en-us/articles/44208889475213-Why-does-Superhuman-Go-for-Mac-need-access-to-accessibility-features)
- [Observed] A developer of a sandboxed app reports that a consuming event tap needs the full override on 27.3, that no prompt appears, and that the user must accept every warning, including warnings about hidden photos and browsing history. A second developer reports that under "Choose Apps" the app is trusted, but its session tap receives no events. — [Apple Developer Forums 860768](https://developer.apple.com/forums/thread/860768?answerId=920049022)
- [Observed] A text-expander developer asked Apple which keyboard APIs trigger the override and whether an assistive-technology entitlement would still allow posting of key events. The Apple engineer's reply pointed to beta 3 and did not answer either question. — [Apple Developer Forums 859368](https://developer.apple.com/forums/thread/859368)
- [Observed] The Vietnamese input method XKey stopped working for a user on 27.3 after the user removed apps from the new list. The maintainer's advice was "Override System Protections -> All". The user objected that a keyboard app should not need access to photos. (16 December 2026) — [XKey issue 343](https://github.com/xmannv/xkey/issues/343)

**App Sandbox and Mac App Store**
- [Search summary] An Apple engineer says a sandboxed app can use Input Monitoring with CGEventTap, but general Accessibility API use in a sandboxed app is not supported. — [Forums 707680](https://developer.apple.com/forums/thread/707680), [Forums 789896](https://developer.apple.com/forums/thread/789896). A different thread says that sandboxing does not prohibit the Accessibility permission, but that creating an AXUIElement for another app would not be possible — [Forums 756130](https://developer.apple.com/forums/thread/756130) (this page returned HTTP 429, so the conflict was not resolved from the source).
- [Search summary] A clipboard manager was rejected under App Review Guideline 2.4.5 because it used `CGEvent.post`. The Apple engineer's view was that the event-posting and event-listening privileges are compatible with the sandbox. — [Forums 820594](https://developer.apple.com/forums/thread/820594)
- [Documented] Grammarly needs two separate privileges in managed deployments: Accessibility and PostEvent. Without PostEvent it can show suggestions but cannot apply them on macOS 27 and later. This shows that reading and writing are separate permissions. — [Grammarly deployment guide](https://support.grammarly.com/hc/en-us/articles/8341875702413-How-to-deploy-Grammarly-for-Mac)

**Secure input fields**
- [Documented] When any process enables Secure Event Input, macOS stops passing keyboard events to all intercept processes (including CGEvent taps), "whether that process is in the foreground or background". Cocoa's `NSSecureTextField` enables it automatically. (Archived 2007 note.) — [Apple TN2150](https://developer.apple.com/library/archive/technotes/tn2150/_index.html)
- [Observed] A user reports that Cursor leaves Secure Event Input on and breaks all system-wide input taps until quit or screen lock. — [Cursor forum](https://forum.cursor.com/t/cursor-leaks-secure-event-input-breaks-all-system-wide-input-taps-until-quit-or-screen-lock/167585) (search summary)
- [Documented] Terminal's "Secure Keyboard Entry" option blocks TextExpander snippets while it is on. — [TextExpander](https://textexpander.com/learn/troubleshooting/mac/secure-input-on-macos-why-textexpander-stops-expanding-snippets) (search summary)

**Electron and Chromium**
- [Documented] Electron enables its accessibility tree when it detects assistive technology. Other tools must set the `AXManualAccessibility` attribute. — [Electron docs](https://www.electronjs.org/docs/latest/tutorial/accessibility)
- [Documented, code] Harper Desktop first tries `AXEnhancedUserInterface`, then falls back to `AXManualAccessibility`, because "Some apps (notably Electron/Chromium ones such as Slack) reject" the first attribute. It waits 3 seconds for Chromium accessibility to settle. — [Harper accessibility_activation.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/mac_broker/accessibility_activation.rs)
- [Search summary] `AXEnhancedUserInterface` is reported to break window managers and animations, and a Chromium document warns of slowdowns, crashes or lockups when accessibility is turned on. — [accessibility-dev list, 2020](https://lists.apple.com/archives/accessibility-dev/2020/Sep/msg00007.html), [Chromium document](https://docs.google.com/document/d/1jN4itpCe_bDXF0BhFaYwv4xVLsCWkL9eULdzjmLzkuk/export?format=pdf)
- [Observed] The text-expander developer above says that writing `kAXSelectedTextAttribute` fails in browsers, Electron apps and web editors. — [Forums 859368](https://developer.apple.com/forums/thread/859368)
- [Documented, code] Harper has a special Discord handler. Its comment reads: "Never fall back to writing AXValue: it changes Discord's rendered text without committing the corresponding draft edit." It sets the selection through accessibility, polls up to 200 ms until the selection is confirmed, then posts a synthetic key event that carries the replacement text. — [Harper discord.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/mac_broker/text_handler/discord.rs)
- [Observed] Accepting a Harper correction in Obsidian (Electron) removed YAML properties and Markdown formatting. — [Harper issue 4371](https://github.com/Automattic/harper/issues/4371)

**Terminals, Google Docs, custom-rendered apps, virtual machines**
- [Documented] Cotypist's compatibility list, the best public map of which Mac apps expose text — [Cotypist compatibility](https://cotypist.app/compatibility):

| Status | Apps |
| --- | --- |
| Works | Safari, Chrome, Edge, Firefox, Apple Mail, Outlook, Word, Pages, Notes, Notion, Obsidian, Messages, Teams, WhatsApp, Terminal.app, iTerm |
| Needs setup | Arc, Dia, Google Docs, main editor of VS Code / Cursor / Windsurf |
| Partial | Slack |
| Not supported | Google Slides, Thunderbird, OneNote, Anki, Zed, Sublime Text, Ghostty, cmux, Warp, Kitty, Final Cut Pro, virtual machines and remote desktops |

- [Documented] Google Docs does not expose enough information unless the user turns on its screen reader and braille support. — [Cotypist help](https://cotypist.app/help/google-docs)
- [Documented] Google Slides is unsupported because its canvas does not expose the cursor position. For unsupported apps, Cotypist says that the app's developer must make the change. — [Cotypist compatibility](https://cotypist.app/compatibility)
- In terminals, Cotypist works in AI agent prompts by default, not in ordinary shell commands [Documented]. — [Cotypist compatibility](https://cotypist.app/compatibility)

**Input Method Kit**
- [Documented] The XKey project's design note prefers `insertText` with a `replacementRange` because it replaces text in one step, without backspaces or flicker. The user must install the bundle and select the input source. The note gives no test data. — [XKey IMKit research](https://github.com/xmannv/xkey/blob/HEAD/XKey/InputMethod/IMKitResearch.md)
- [Search summary] Client apps do not all honour `replacementRange`. A Mozilla thread from about 2013 says Chromium ignored it; the current state was not verified. — [Mozilla bug 875674](https://bugzilla.mozilla.org/show_bug.cgi?id=875674)

**Spell server**
- [Documented] An `NSSpellServer` service appears as a dictionary in apps that use `NSSpellChecker`. — [Apple NSSpellServer](https://developer.apple.com/documentation/foundation/nsspellserver)
- [Search summary] Developers report that apps call a third-party service for spelling but not for grammar, and that automatic language detection does not select third-party languages. — [Forums 801050](https://developer.apple.com/forums/thread/801050), [Forums 801054](https://developer.apple.com/forums/thread/801054)

### Inferences
- [Inference] A new, small tool is at a disadvantage against Grammarly on macOS 27.3: existing grants carry over, while a new tool must ask for the full override until Apple publishes the entitlement process. Apple describes the entitlement for "assistive technologies"; whether a grammar corrector qualifies is unknown.
- [Inference] The spell server is the safest route (the host app draws and applies corrections) but it covers only apps that use the system text checker, so it cannot be "all apps".

### Gaps
- Java apps and games: no reliable source found.
- Apple's Input Method Kit reference pages were not read, so what an input method can read from the client is not confirmed here.
- Entitlement name, criteria and request form for macOS 27.3: not found. Apple says details will follow.

## 2. Windows and Linux: what are the equivalents and limits?

### Takeaway
Windows has the best-designed API for this job (Text Services Framework), but only for apps that support it, and UI Automation's text pattern is read-only. On Linux, Wayland has no general way for an ordinary app to read and change text in other apps; an input method is the practical route.

### Cited Findings

**Windows**
- [Documented] A Text Services Framework text service "obtains text from, and provides text to, any TSF-enabled application" with "continuous access to the document buffer". — [Microsoft Learn, TSF](https://learn.microsoft.com/en-us/windows/win32/tsf/why-use-text-services-framework)
- [Search summary] UI Automation: `ITextProvider` "does not support setting the value of a control". Multi-line edit controls expose text through TextPattern, not ValuePattern, so a client must simulate input to write. — [Microsoft Learn, Value pattern](https://learn.microsoft.com/en-us/dotnet/framework/ui-automation/implementing-the-ui-automation-value-control-pattern), [ValuePattern.SetValue](https://learn.microsoft.com/en-us/dotnet/api/system.windows.automation.valuepattern.setvalue?view=windowsdesktop-8.0)
- [Documented] `SendInput` can only inject into apps at an equal or lower integrity level, and neither the return value nor `GetLastError` shows that this block was the cause. Keys the user holds down can interfere with injected input. — [Microsoft Learn, SendInput](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-sendinput)
- [Documented] A low-level keyboard hook that exceeds its timeout (maximum 1,000 ms) is "silently removed"; the app cannot know. Microsoft advises that the hook hand off work and return immediately. — [Microsoft Learn, LowLevelKeyboardProc](https://learn.microsoft.com/en-us/windows/win32/winmsg/lowlevelkeyboardproc)
- [Documented, code] Harper Desktop for Windows uses UI Automation text and value patterns on a dedicated worker thread. — [Harper automation_service.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/windows_broker/automation_service.rs)

**Linux**
- [Documented] Wayland's `text-input-v3`: the app sends the text around the cursor, limited to 4,000 bytes. The input method can ask the app to delete text around the cursor. A password purpose exists in the protocol. Mutter, KWin, Sway, Hyprland, COSMIC and others list support. — [wayland.app text-input-v3](https://wayland.app/protocols/text-input-unstable-v3)
- [Observed] In fcitx5-lotus on GNOME 51 Wayland with a Chromium browser, fast typing lost letters about once every 10 to 15 words ("thầy" became "tầy"). The reporter blamed ordering between IBus commits and simulated backspaces that relied on a 20 ms delay. Closed as completed in December 2026. — [fcitx5-lotus issue 753](https://github.com/LotusInputMethod/fcitx5-lotus/issues/753)
- [Search summary] AT-SPI was designed for X11 without Wayland's security model. A proposed Wayland accessibility input protocol exists; no evidence was found that it shipped. — [wayland-devel, 2021](https://lists.freedesktop.org/archives/wayland-devel/2021-February/041742.html), [wayland-protocols issue 149](https://gitlab.freedesktop.org/wayland/wayland-protocols/-/issues/149)
- [Search summary] An older list discussion says GNOME did not implement `input-method-v2`, while other major compositors did. Current state not verified. — [wayland-devel, 2021](https://lists.freedesktop.org/archives/wayland-devel/2021-February/041736.html)

### Inferences
- [Inference] The low-level hook timeout means that a model must never run inside the keyboard callback. The same design rule is sensible for a macOS event tap.
- [Inference] On Wayland, a corrector built as an IBus or Fcitx5 input method (or an add-on to one) is more realistic than a separate desktop app.

### Gaps
- Which popular Windows apps are not TSF-enabled: not found.
- What AT-SPI can write today on GNOME or KDE, and the current status of GNOME's newer accessibility work: not established.

## 3. How do existing tools do it?

### Takeaway
Grammarly, LanguageTool and Harper read text through the accessibility API. Harper code shows underlines and writes only after the user accepts; the others appear to work the same way (inference). Even Harper, which is open source and rule-based, needs per-app code and still has open bugs for lost formatting, crashes and idle CPU use.

### Cited Findings

**Grammarly / Superhuman Go**
- [Documented] Uses macOS Accessibility to read and PostEvent to apply changes. — [Grammarly deployment guide](https://support.grammarly.com/hc/en-us/articles/8341875702413-How-to-deploy-Grammarly-for-Mac)
- [Documented] Users can block it in chosen apps. — [Grammarly Support](https://support.grammarly.com/hc/en-us/articles/4406998780813) (search summary)

**LanguageTool**
- [Search summary] The Mac app reads text through the Accessibility permission. The vendor says it does not check text in an app that the user has not enabled. — [LanguageTool help](https://help.languagetool.org/hc/en-us/articles/39254517774487), [LanguageTool Mac app](https://languagetool.org/insights/post/product-mac-app)

**Harper Desktop (Apache-2.0, code read directly)**
- [Documented] Supports macOS and Windows. A separate "highlighter" process reads and writes text through the platform accessibility API, checks it, and draws highlights in an invisible window on top of all other windows. — [Harper Desktop architecture](https://github.com/Automattic/harper/blob/HEAD/docs/contributors/desktop.md)
- [Documented, code] The default write method replaces the entire field value (`set_value` with the full updated string). Discord and Apple Mail have their own handlers. "A handler error must never trigger a second edit." — [default.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/mac_broker/text_handler/default.rs), [router.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/mac_broker/text_handler/router.rs)
- [Documented, code] It waits for typing to pause and clears old suggestions when the text changes: "A suggestion must never target offsets from a different snapshot." — [debounce.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/debounce.rs)
- [Documented, code] The curated macOS list has nine apps, including TextEdit, Mail, Messages, Notes, Slack, Discord and Telegram. — [integration.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/config/integration.rs)
- [Observed] Open issues: a suggestion does not apply in Microsoft Word ([4126](https://github.com/Automattic/harper/issues/4126)); about 21% of one CPU core while idle on an M1 MacBook Air ([4493](https://github.com/Automattic/harper/issues/4493)); crashes while walking the accessibility tree on macOS 27.0.1 ([4963](https://github.com/Automattic/harper/issues/4963)).
- [Observed] No setting to skip non-English text, so "almost every word gets underlined" when a user writes another language. Opened 24 December 2026. — [Harper issue 5349](https://github.com/Automattic/harper/issues/5349)
- Conflict: Harper's website FAQ is reported as macOS only ([writewithharper.com/desktop](https://writewithharper.com/desktop), search summary), but the repository documents a signed Windows build.

**Cotypist**
- [Documented] Runs on Apple Silicon Macs only and needs apps to expose their text fields. — [Cotypist compatibility](https://cotypist.app/compatibility)

### Inferences
- [Inference] The "suggest, then accept" design is a response to unreliable writes as much as to model errors: a wrong underline costs nothing, while a wrong automatic write can delete formatting (Harper issue 4371).

### Gaps
- No Grammarly engineering post on its desktop text-access layer was found.
- Whether Grammarly, LanguageTool or Cotypist register text changes with the app's undo: not found.

## 4. Real-time quality: latency, accuracy, over-correction, undo and cursor

### Takeaway
Speed is no longer the blocker: small local models reach typing speed. Precision is. Prompted without care, frontier LLMs make edits that match the reference only about half the time, and even the best systems are at about 82% precision on the standard English benchmark.

### Cited Findings

**Latency**
- [Documented] Google's Pixel 6 grammar model: 20 MB, under 22 ms for 60 input characters on the phone CPU. It was trained on sentence prefixes as well as full sentences, so it does not "correct" unfinished sentences. It runs after the user types more than three words. — [Google Research](https://research.google/blog/grammar-correction-as-you-type-on-pixel-6/)
- [Documented] Grammarly's on-device model: about 1 billion parameters, Llama base, 4-bit, MLX, about 210 tokens per second on an M2 Mac. Its minimum target was 50 tokens per second. The post gives no accuracy numbers and lists weak points: uncommon proper nouns, articles and tense. — [Grammarly Engineering](https://www.grammarly.com/blog/engineering/efficient-on-device-writing-assistance/)
- [Documented] A small Vietnamese spelling model (0.1B parameters) reports 48 to 125 ms mean per sentence. — [nrl-ai/vn-spell-correction-small](https://huggingface.co/nrl-ai/vn-spell-correction-small)

**Accuracy and over-correction (BEA-2019 test set; F0.5 weights precision above recall)**

| System | Precision | Recall | F0.5 |
| --- | --- | --- | --- |
| Gemini 3.1 Pro, plain prompt | 53.32 | 73.81 | 56.45 |
| GPT-5.4, plain prompt | 51.37 | 73.68 | 54.68 |
| Claude Opus 4.6, plain prompt | 68.77 | 71.33 | 69.27 |
| Qwen3-8B, plain prompt | 54.11 | 65.85 | 56.11 |
| Qwen3-8B, optimised prompt, batch of 5 | 72.14 | 58.21 | 68.84 |
| Gemini 3.1 Pro, optimised prompt, batch of 15 | 82.29 | 65.66 | 78.32 |
| Gemma 2 27B, fine-tuned (Staruch et al., 2025) | 82.28 | 67.03 | 78.70 |

- [Documented] Table source: Karpo and Chernodub, "Larger Context Window, Fewer Overcorrections: Optimizing Prompts and Batching for Minimal-Edit Grammatical Error Correction", accepted for EMNLP 2026 Findings. The paper says prompted LLMs "systematically overcorrect" by "rewriting well-formed spans". — [arXiv 2609.10810](https://arxiv.org/abs/2609.10810)
- [Documented] The gains came from sending several sentences in one request. With one sentence per request, Qwen3-8B left 43.8% of sentences unchanged; with 120 it left 80.7% unchanged. — [arXiv 2609.10810](https://arxiv.org/abs/2609.10810)
- [Documented] Small supervised models show the opposite error: they under-correct. GECToR-2024 has precision 77.7 and recall 59.0; adding LLM over-correction and then a small fixing model (PoCO) gives 78.0 and 67.8. — [arXiv 2509.20811](https://arxiv.org/abs/2509.20811)
- [Documented] Small general models without good tuning are poor: Gemma 2B scored about 25 GLEU on JFLEG against about 75 for GPT-3.5 Turbo. No latency was reported. — [arXiv 2601.03874](https://arxiv.org/abs/2601.03874)

**Undo, cursor and ordering**
- [Documented, code] Harper checks that the text, focus and selection are unchanged before it writes, and refuses "stale" suggestions. — [discord.rs](https://github.com/Automattic/harper/blob/HEAD/harper-desktop/src-tauri/src/mac_broker/text_handler/discord.rs)
- [Search summary] A 2008 Apple mailing-list post says that setting a text area's value through accessibility did not register with Undo in TextEdit. Very old, and the page returned an error. — [accessibility-dev, 2008](https://lists.apple.com/archives/accessibility-dev/2008/Jan/msg00024.html)
- [Observed] Injected replacements can lose a race with the user's next key: "việt" became "vitệ". Upstream's test counted 251 wrong words out of 300 in Chrome before the fix and 0 of 100 after, when events were posted at the event tap's own position instead of the end of the session queue. The pull request was open and unreviewed when read. — [Gõ Nhanh PR 431](https://github.com/khaphanspace/gonhanh.org/pull/431)

### Inferences
- [Inference] At 210 tokens per second, a 20-word sentence (roughly 27 tokens) takes about 0.13 s to generate; at 50 tokens per second, about 0.5 s. Prompt processing time is extra.
- [Inference] At 82% precision, about one edit in five differs from the reference. Some of those are acceptable alternatives, because the metric counts any unmatched edit as wrong, so the real harm rate is lower. It is still too high to apply all edits silently.
- [Inference] The batching gain does not transfer directly to typing, because real-time correction usually has one new sentence. Sending earlier sentences as context was not tested as such by the paper.
- [Inference] These scores are for English learner essays, not chat, code comments or mixed Vietnamese and English.

### Gaps
- No published side-by-side latency comparison of local models and cloud LLMs for grammar correction was found.
- No published acceptance or undo rates for automatic correction in a desktop tool were found.

## 5. Vietnamese: input methods, conflicts and engines

### Takeaway
The open-source Vietnamese input methods examined on Mac (OpenKey, XKey, Gõ Nhanh) already do what an automatic corrector does: watch keys, send backspaces, and retype. Two such tools on the same keystrokes conflict. No mainstream grammar tool checked here was confirmed to support Vietnamese; the options found are small spelling models, and they fail on raw Telex errors.

### Cited Findings

**How the input methods send text**
- [Documented, code] OpenKey creates a CGEventTap at the session level, then posts backspaces and new characters through the tap. It keeps lists of apps that need special handling. — [OpenKey.mm](https://github.com/tuyenvm/OpenKey/blob/HEAD/Sources/OpenKey/macOS/ModernKey/OpenKey.mm), [OpenKeyManager.m](https://github.com/tuyenvm/OpenKey/blob/HEAD/Sources/OpenKey/macOS/ModernKey/OpenKeyManager.m)
- Example: to type "đ", the user presses `d` twice. The input method sends a backspace, then "đ" [Observed, maintainer]. — [OpenKey issue 37](https://github.com/tuyenvm/OpenKey/issues/37)
- [Documented] XKey offers event-based and Input Method Kit modes, with per-app injection methods (fast, slow, selection, autocomplete, direct accessibility, passthrough) and adjustable delays. — [XKey README](https://github.com/xmannv/xkey)
- [Observed] A Windows user report describes UniKey as a global low-level keyboard hook tool. — [Claude Code issue 85238](https://github.com/anthropics/claude-code/issues/85238)

**Documented conflicts with autocorrect, autocomplete and text replacement**
- [Observed, maintainer] Browser address-bar autocomplete: the injected backspace deletes the highlighted suggestion instead of the letter, which gives "dđ". OpenKey's fix sends an empty character first; Chrome on Mac needed a second fix that selects the letter with Shift+Left, and that one breaks Google Sheets. — [OpenKey issue 37](https://github.com/tuyenvm/OpenKey/issues/37)
- [Observed] macOS Text Replacement: with `cu` set to expand to `see you`, typing "cũng" gave "see yoũng" (Big Sur). — [OpenKey issue 183](https://github.com/tuyenvm/OpenKey/issues/183)
- [Documented] Gõ Nhanh's guide says macOS automatic spelling correction can change text while the user types Vietnamese, and advises turning it off. It also lists problems in Google Docs, Excel, terminals and address bars, says Secure Input makes diacritics disappear, and advises running only one Vietnamese input method. — [Gõ Nhanh common issues](https://github.com/khaphanspace/gonhanh.org/blob/HEAD/docs/common-issues.md)
- [Observed] Terminal AI tools: Claude Code handled the backspace but did not insert the replacement character, so letters were lost. A community patch exists; whether current versions still need it was not checked. — [claude-code-vietnamese-fix](https://github.com/manhit96/claude-code-vietnamese-fix), [OpenKey issue 319](https://github.com/tuyenvm/OpenKey/issues/319)

**Engines that support Vietnamese**

| Engine | Vietnamese | Evidence |
| --- | --- | --- |
| LanguageTool open source | No module: `vi` is not in the language list | [Documented, code: language modules](https://github.com/languagetool-org/languagetool/tree/HEAD/languagetool-language-modules) |
| Harper | English only; other languages get underlined | [Observed: issue 5349](https://github.com/Automattic/harper/issues/5349) |
| Grammarly | Not found | — |
| Google Docs spell check | Used as a comparison tool in a Vietnamese paper, which reports beating it with 86.24 BLEU | [Documented: arXiv 2405.02573](https://arxiv.org/abs/2405.02573) |
| nrl-ai/vn-spell-correction-small | Spelling and diacritics only, no grammar or style | [Documented: model card](https://huggingface.co/nrl-ai/vn-spell-correction-small) |

- [Documented] That model scores 89 to 99% word accuracy on synthetic tests, but 78.99% on 200 real sentences and only 16.45% on real Telex keystroke errors. The base version gets 19.15% on the same Telex slice; other public models get 11 to 19%. These are self-reported. — [small model card](https://huggingface.co/nrl-ai/vn-spell-correction-small), [base model card](https://huggingface.co/nrl-ai/vn-spell-correction-base)
- [Documented] Academic work: VSEC includes a realistic test set of 9,341 sentences with 11,202 errors. — [arXiv 2111.00640](https://arxiv.org/abs/2111.00640) (search summary)

### Inferences
- [Inference] A Telex error such as `dduwojc` for "được" is better fixed by Telex rules (replay the keys through a Vietnamese engine) than by a neural spelling model.
- [Inference] A corrector must act only after the Vietnamese input method has finished a word, and must ignore events that the input method injected. Otherwise it can "correct" a half-typed syllable or make the input method's backspace count wrong.
- [Inference] Language must be detected per sentence or phrase, because the user mixes English and Vietnamese. An English-only engine will mark all Vietnamese text.

### Gaps
- Grammarly with Unikey, EVKey, OpenKey or GoTiengViet: no documented conflict found. Absence of a report is not proof of compatibility.
- EVKey and GoTiengViet internals, and the macOS built-in Telex: no primary source found on how they send text.
- No LLM benchmark for Vietnamese grammatical error correction was found.

## 6. Privacy, security and enterprise limits

### Takeaway
A system-wide corrector needs almost the same access as a keylogger, and Apple's 27.3 warning now says so to users. Documented incidents come mainly from cloud features and browser extensions that sent or exposed text.

### Cited Findings
- [Search summary] February 2018: Tavis Ormandy (Google Project Zero) found that Grammarly's browser extension exposed authentication tokens to websites, which could open a user's saved documents. Reports gave about 22 million Chrome users. Grammarly fixed it quickly and said it had no evidence of misuse. — [TechTarget](https://www.techtarget.com/cybersecurity/news/252434649/Grammarly-vulnerability-exposed-user-documents), [Engadget](https://www.engadget.com/2018/02/06/grammarly-patches-serious-vulnerability/)
- [Search summary] September 2022, "spell-jacking": otto-js found that Chrome's Enhanced Spellcheck and Microsoft Editor sent form data to Google and Microsoft, including passwords when the user clicked "show password". Both features were optional. — [Dark Reading](https://www.darkreading.com/application-security/spellchecking-google-chrome-microsoft-edge-browsers-leaks-passwords), [ITPro](https://www.itpro.com/uk/security/vulnerability/370010/what-is-spell-jacking)
- [Observed] February 2022: a user reported that Grammarly for Windows became active when text was entered in the Enpass password manager. It is not known whether text was captured, and the thread shows no resolution. — [Enpass forum](https://discussion.enpass.io/topic/28120-block-grammarly-for-windows-from-being-triggered-in-enpass/)
- [Documented] Enterprise: administrators deploy a privacy profile with both Accessibility and PostEvent. Apple's newer App Settings declaration does not support PostEvent, so Grammarly advises against it. — [Grammarly deployment guide](https://support.grammarly.com/hc/en-us/articles/8341875702413-How-to-deploy-Grammarly-for-Mac)
- [Documented] On 27.3, a persistent indicator shows when an app actively uses the override, and a profile-granted Accessibility setting is locked in System Settings. — [Apple enterprise notes](https://support.apple.com/en-us/148830)

### Inferences
- [Inference] Local processing removes the network risk shown by the 2018 and 2022 incidents. It does not remove the local risk: a compromised tool with this permission can still read everything the user types.
- [Inference] Secure Event Input does not protect a "show password" field that has become a plain text field, so a tool must also exclude password managers, banking sites and similar apps by default.

### Gaps
- No confirmed breach caused by a desktop, system-wide grammar tool was found. The search was not exhaustive.
- Which companies block such tools by policy: not researched.

## 7. Why few products correct automatically everywhere, and what a workable design looks like

### Takeaway
Automatic correction in all apps needs five things at the same time: reliable read, reliable write, high precision, safe undo and a very broad permission. Each one fails in some apps, so products choose "suggest and accept". A workable design applies only near-certain fixes automatically, in tested apps, and suggests everything else.

### Cited Findings
- The facts that support this section are in sections 1 to 6. Main ones: apps that expose no text ([Cotypist](https://cotypist.app/compatibility)); writes that damage content ([Harper 4371](https://github.com/Automattic/harper/issues/4371)); injection races ([Gõ Nhanh PR 431](https://github.com/khaphanspace/gonhanh.org/pull/431)); over-correction ([arXiv 2609.10810](https://arxiv.org/abs/2609.10810)); permission friction ([Apple 27.3 notes](https://developer.apple.com/documentation/macos-release-notes/macos-27_3-release-notes)).

### Inferences
All of this section is the researcher's design inference. It has not been built or tested.

```
key typed -> Vietnamese input method finishes -> word or sentence boundary
          -> read field text + selection (Accessibility)
          -> skip? secure field / blocked app / code / terminal / URL
          -> detect language per phrase
             |- Tier 1: rules (typo list, Telex replay)  -> apply automatically
             |- Tier 2: small local model, minimal edits -> underline, user accepts
             |- Tier 3: LLM rewrite                      -> only on a hotkey
          -> before write: same app, same focus, same text? if not, drop the edit
          -> write smallest range; read back; keep original for one-key undo
```

1. Trigger at a word or sentence boundary after a short pause, not on each key.
2. Use an allowlist of apps with a per-app write method, as Harper and XKey do. Prefer "set selection, then insert text" over replacing the whole field value.
3. Apply automatically only what is close to certain. Send model edits to an underline.
4. Never edit the word that is being typed, and never edit after the cursor has moved.
5. Keep the tool's own undo record, because the app's undo is not guaranteed to include the change.
6. If the user reverts a correction, do not make it again, and offer to add the word to the dictionary.
7. Run the model locally and outside the keyboard callback. Do not store text by default.

Build options for this reader:

| Option | Coverage | Fit with Vietnamese | Effort and risk |
| --- | --- | --- | --- |
| Hotkey: select, fix, paste | Wide; needs selectable text and working paste | Good; acts after typing | Lowest; not real time |
| Extend Harper Desktop (Apache-2.0) | Curated apps plus user-added ones | Weak now; English only | Medium; inherits open bugs |
| Extend an open-source Vietnamese input method | Wide for the word being typed | Best; one tool owns the keystrokes | Medium; little sentence context. OpenKey is GPL-3.0 |
| New accessibility app | Same limits as Cotypist | Needs coordination with the input method | Highest; 27.3 permission friction |

- The least obvious option is the third: put automatic spelling fixes inside the Vietnamese input method, because it already owns the backspace-and-retype step. That removes the two-tools conflict.
- Counterpoint: if the reader's real need is good grammar and not hands-free typing, the hotkey option gives most of the value at a small part of the risk.

### Gaps
- No published product data shows how often users accept or reverse fully automatic corrections on desktop, so the "near-certain only" threshold needs the builder's own measurement.
- Whether any shipping product does fully automatic model-based correction in all apps was outside this scope (product survey is a separate task).
