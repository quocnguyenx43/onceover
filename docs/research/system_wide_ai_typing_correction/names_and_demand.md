# Names ("skydive", "grokbot") and user demand for system-wide typing correction

Research date: 2026-12-28. "HN" is Hacker News. Quotes are verbatim, typos included, with usernames removed.

## What are "skydive" and "grokbot"?

### Takeaway
Both names are real, and neither is misspelled. "Skydive" is OpenAI Skydive (launched 2026-12-14). "Grokbot" is Grok Bot from xAI (beta launched 2026-08-11). Neither is described as a typing corrector: they are agents that do tasks. The user most likely means "present across the whole computer like these", not "corrects like these".

| Candidate | What it is | Active across the computer? | Corrects typing? | Status | Match confidence |
| --- | --- | --- | --- | --- | --- |
| OpenAI Skydive | Voice or text agent in the ChatGPT desktop app | Yes: sees the screen, clicks and types in local apps, opens with a shortcut | Not documented | Live on macOS and Windows | High for "skydive" |
| Grok Bot (xAI) | Always-on agent on its own cloud computer | Partly: desktop app plus screen selection; the work runs in the cloud | Not documented | Live, paid plans | High for "grokbot" |
| Sky (Software Applications Incorporated) | Mac assistant bought by OpenAI in October 2025 | Was planned to be | Not found | Never released publicly before the sale | Low |
| skydive.com desktop | A different company: agents that use local files (macOS) | Local files and context | Not stated | Downloadable | Low |
| Clicky / HeyClicky | Cursor-side screen assistant | Yes, overlay | Not found | Live | Not a name match; similar form |
| Wispr Flow, Superwhisper | Dictation in any app | Yes, for speech | Cleans dictated speech, not live typing | Live | Not a name match; similar form |

### Cited Findings
OpenAI Skydive
- "Skydive is a new interface for your computer that turns words into actions." It can "click, type, and navigate through your apps on your desktop." Dated 2026-12-14; Windows added 2026-12-18. The page says nothing about typing correction — [OpenAI](https://openai.com/index/meet-skydive/)
- Default Mac shortcut is Control + Space. It needs Screen Recording, plus a separate permission to click and type. It has custom instructions. Usage is metered: "Background listening counts even when you're not speaking." — [OpenAI Help](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)
- Supports macOS 26 or later and Windows 10 version 2004 or later. Users can add "specific rules and preferences you want Skydive to respect." — [ChatGPT docs](https://learn.chatgpt.com/docs/features/skydive)
- Plans: Pro (not in the EEA, UK or Switzerland) and Business Premium seats. Eligible users have a free promotion of up to 60 minutes each week until 2027-01-02 — [OpenAI Help](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)
- The launch thread had 1,706 points and 1,481 comments when checked — [HN, 2026-12-14](https://news.ycombinator.com/item?id=50895017)
- Open-source reactions appeared within days: [Opensky](https://github.com/saadkamal/opensky), [divemakeup](https://github.com/web-casa/divemakeup), [Dardo](https://github.com/manurueda/dardo). They are listed on HN as Skydive alternatives, not typing correctors.

Grok Bot
- Launch thread 2026-08-11, 351 points, linked to x.ai/bot — [HN](https://news.ycombinator.com/item?id=49261514)
- Each Bot works on a "persistent cloud computer with a browser, a file system, and a terminal". Clients: macOS, Windows, Linux, iPhone, iPad, Android. Included from the $30/month plan (secondary source, prices checked 2026-10-30) — [Lindy, a competitor](https://www.lindy.ai/blog/grok-bot)
- Screen selection arrived 2026-12-11 on Mac, Windows and Linux: select an on-screen item and ask about it (secondary, citing an X post) — [Let's Data Science](https://letsdatascience.com/news/grok-bot-adds-desktop-screen-selection-for-mac-windows-and-l-8b0268ea)

Others
- OpenAI bought Sky's maker; announced 2025-10-23 — [TechCrunch](https://www.techcrunch.com/2025/10/23/openai-buys-sky-an-ai-interface-for-mac/)
- skydive.com: "Download Skydive for Desktop to let your agents work with files and context only on your local machine." macOS download only; no typing correction mentioned — [skydive.com](https://www.skydive.com/desktop)
- Clicky is an MIT-licensed macOS companion by the cursor — [GitHub](https://github.com/farzaa/clicky). One guide says it was renamed HeyClicky in May 2026 and reached Windows on 2026-10-23; not confirmed elsewhere — [Beginners in AI](https://beginnersinai.org/heyclicky/)
- Wispr Flow dictates into nearly any Mac app; a reviewer highlights text and uses Command Mode to polish it — [Cult of Mac](https://www.cultofmac.com/reviews/wispr-flow-mac-speech-to-text-app-review)

### Inferences
- The phrase "active on the whole PC like skydive or grokbot" fits a permanent, shortcut-accessible, customizable desktop presence. That is an interface reference, not a feature match.
- Skydive custom instructions show that "preferences" is a familiar expectation, but Skydive is metered by the minute and needs screen access. That makes it a poor model for always-on typo fixing.
- Sky may be an ancestor of Skydive, but no source read here states that link.

### Gaps
- The user did not confirm either reading.
- The official Grok Bot launch page returned HTTP 403, so Grok Bot details are from secondary sources.
- "Not documented" is not proof that Skydive or Grok Bot cannot fix selected text when asked.
- Cluely was not examined beyond search results.

## What do users ask for, praise and hate?

### Takeaway
People like Grammarly's coverage of many apps. They complain about privacy, an intrusive interface, missing apps, price, and LLM rewrites that remove their voice. Direct requests for "fix my typos everywhere" exist but are few in this sample.

### Cited Findings
Direct requests and praise for coverage
- "Are there any open-source tools for MacOS that would autocorrect in browsers and electron based apps?" The post had 1 point — [HN, 2023-08-19](https://news.ycombinator.com/item?id=37191459)
- "the huge part of Grammarly's magic is that it's not just in the browser, but in any text input on desktop [...] Linux is woefully underserved" — [HN, 2024-09-18](https://news.ycombinator.com/item?id=41577343)
- Obsidian request, 2023-10-01: "Autocorrect words as we type - as available system-wide in macOS." The poster called the gap "what's stopping me from paying for Sync." Another reply, 2024-06-18: "This is the biggest pain point for me writing on Obsidian." Some users could not reproduce it; others blamed Electron — [Obsidian Forum](https://forum.obsidian.md/t/support-os-level-auto-correct-text-correction-in-macos/68567)
- Apple Writing Tools "work better than I expected and are available in almost every text field" — [HN, 2025-05-02](https://news.ycombinator.com/item?id=43870894)

Grammarly: privacy
- "Grammarly is a keylogger. It's astounding any enterprise allows it to run on their endpoints." — [HN, 2025-10-29](https://news.ycombinator.com/item?id=45751843)
- A dyslexic former subscriber used only the web app because installing the app "is for all intentness and purposes is installing a key logger" — [HN, 2025-06-21](https://news.ycombinator.com/item?id=44336321)
- Grammarly denies being a keylogger; the quoted denial and a rebuttal are in this comment — [HN, 2023-08-08](https://news.ycombinator.com/item?id=37043150). "Keylogger" is these users' label, not a finding.

Grammarly: intrusive, unreliable, missing apps
- "an invasive keyboard replacement that was supposed to work everywhere but performed poorly across most programs" — [HN, 2025-07-01](https://news.ycombinator.com/item?id=44436851)
- "even though I like it, I will not run it" (called "particularly intrusive") — [HN, 2025-10-30](https://news.ycombinator.com/item?id=45760322)
- "Floating Widget is CONSTANTLY blocking text input." — [r/Grammarly, 2026-02-23](https://reddit.com/r/Grammarly/comments/1rcgs0t/grammarly_is_a_ui_nightmare/), read through [an aggregator](https://opiniondeck.com/reddit/grammarly-complaints/)
- "it only works in browser and in notes. Does not work at all in canva" — [r/Grammarly, 2026-02-17](https://reddit.com/r/Grammarly/comments/1r6r224/grammarly_failing_in_canva_and_desktop_apps/), same aggregator
- A company traced a Chrome crash on a GIF to the installed Grammarly desktop app; commenters suspected its accessibility access — [HN, 2023-11-30](https://news.ycombinator.com/item?id=38479500)

Price
- On Fixkey, a Mac hotkey fixer: "Monthly fee is a dealbreaker." — [HN, 2024-02-02](https://news.ycombinator.com/item?id=39225588). A counterview: "The pricing is not that bad given Grammarly is $12 / month and is getting progressively worse" — [HN, 2024-02-02](https://news.ycombinator.com/item?id=39224943)

Rewriting and voice
- "all your writing takes the tone of the LLM, you loose your personality/style" (subscription cancelled) — [HN, 2024-09-18](https://news.ycombinator.com/item?id=41576798)
- Grammarly now seems to "just want to shave everything down to be as bland as possible." — [HN, 2026-04-15](https://news.ycombinator.com/item?id=47782263)
- "Grammarly keeps softening everything." — [r/Grammarly, 2026-05-14](https://reddit.com/r/Grammarly/comments/1td1n26/grammarly_keeps_fixing_my_copy_into_something/), same aggregator

macOS and Windows autocorrect
- "it's more difficult to cancel a correction because I have to move my hand off the keyboard [...] and frankly it's often just an absurd correction." — [HN, 2013-12-26](https://news.ycombinator.com/item?id=6966192)
- "keeps on highlighting correct words and suggesting incorrect words [...] I turned it off." — [HN, 2022-03-06](https://news.ycombinator.com/item?id=30578919)
- On Microsoft Teams: "every time I log in again it switches itself on again [...] I do not ever want this shitty tool to change words as I'm typing." — [HN, 2026-01-15](https://news.ycombinator.com/item?id=46631233)

### Inferences
- The strongest complaint pattern is trust: who sees the text, and who changed it.
- Users separate "fix my error" from "rewrite my sentence". A minimal-edit default would answer the voice complaint.
- Small Show HN launches in this category drew little attention: Charm 3 points, TextFix 2, Friendware 2, against 645 for Harper and 416 for Scramble, both open source. HN points are a weak demand signal.

### Gaps
- Reddit and X were not searched directly, because the documented local tools need a login. The Reddit quotes come from one aggregator and were not checked at source.
- Product Hunt comments and app store reviews were not found. Windows-specific evidence is thin.
- No survey or usage data was found on demand.

## Automatic silent fixing, suggestions, or a hotkey?

### Takeaway
In this sample, more users object to silent replacement than ask for it. The support for automatic fixing is real but smaller, and comes mostly from people with dyslexia. The sample is self-selected and leans to developers, so it cannot give a ratio for the general public.

### Cited Findings
Against silent replacement
- "Spellcheck and suggestions are fine, autocorrect absolutely not... The more languages you need to type, the worse it becomes." — [HN, 2017-12-24](https://news.ycombinator.com/item?id=15999003)
- "it really bothers me when something I just typed magically changes [...] I like that what I type is exactly what appears" (disabled on iPhone and Mac) — [HN, 2023-09-17](https://news.ycombinator.com/item?id=37545123)
- Prefers a keyboard that "just proposes fixes but leaves it to you to select the suggestion" — [HN, 2021-08-17](https://news.ycombinator.com/item?id=28212301)
- "Auto Correct is fundamentally flawed since the OS doesn't know what context it is, nor what language(s) you are typing." — [HN, 2023-08-19](https://news.ycombinator.com/item?id=37191692)

For automatic fixing
- "You need a sentence \"fixer\" mode which runs without a shortcut key [...] just a prompt like \"Correct any typos including finding word boundaries in this sentence\"" (feedback on Fixkey, in the context of dyslexic students) — [HN, 2024-02-02](https://news.ycombinator.com/item?id=39225701)
- "Auto correct is a savior" (fat fingers, dyslexia) — [HN, 2017-12-25](https://news.ycombinator.com/item?id=16002006)
- "if you're dyslexic, autocorrect is essentially assistive technology [...] that doesn't mean I want to be turning it on/off every time I switch context." — [HN, 2018-05-09](https://news.ycombinator.com/item?id=17030244)

For a hotkey
- "Love the key binding to select & fix the current line!" — [HN, 2024-02-02](https://news.ycombinator.com/item?id=39226198)
- A dyslexic maker built TextFix, which fixes selected text and pastes it back, after paying about £8/month for Raycast AI "just to do this" (maker post, so partly marketing) — [HN, 2026-02-10](https://news.ycombinator.com/item?id=46960983)

Suggestions can also distract
- On Harper: "maybe add a \"delay\" so it doesn't think the currently-being-typed word is a mistake (let me finish typing first!)" — [HN, 2025-06-21](https://news.ycombinator.com/item?id=44333379)

How vendors answer the objection (vendor claims, not user opinion)
- Typo fixes words automatically. "Press Backspace right after a correction and Typo puts back exactly what you typed." It "stays out of password fields, terminals and code editors", runs locally, and accepts a personal vocabulary — [Typo](https://typoapp.ai/en/)
- Charm triggers grammar fixes at punctuation boundaries and runs locally — [Show HN, 2026-05-22](https://news.ycombinator.com/item?id=48236589)

### Inferences
- The objections name specific failures: wrong word, wrong language, hard undo, no consent. A design with high-confidence typo fixes only, one-key undo, a visible change mark, per-app rules and a hotkey for larger edits answers each one. This is a design hypothesis, not tested demand.
- Many anti-autocorrect quotes are about phones and older engines. They may overstate resistance to a context-aware desktop tool.

### Gaps
- No controlled comparison of silent, suggested and hotkey correction was found.
- No independent error rate was found for any system-wide corrector.

## Which products failed, pivoted or shut down?

### Takeaway
No confirmed shutdown of a product built for automatic whole-computer correction was found. The documented changes are in adjacent writing tools, and the one vendor-stated economic reason is the cost of free users.

### Cited Findings
- LanguageTool limited its browser extension to Premium users (thread opened 2026-02-05). Quoted notice: "The rise of generative AI has made it more challenging to sustainably monetize our offering." — [MalwareTips forum](https://malwaretips.com/threads/languagetool-ends-free-use-of-browser-extension-are-there-good-alternatives.139517/) (secondary copy of the notice)
- Microsoft retired the Editor extensions for Edge and Chrome on 2025-10-31; the stated reason was that the core functions are now in Edge — [Security Online](https://securityonline.info/a-new-push-for-edge-microsoft-retires-its-popular-editor-extension/)
- Grammarly renamed itself Superhuman and launched an AI assistant in October 2025 — [HN thread title, 2025-10-29](https://news.ycombinator.com/item?id=45751843)
- One user says Grammarly replaced an app "that worked perfectly" with the work-everywhere version — [HN, 2025-07-01](https://news.ycombinator.com/item?id=44436851)

### Inferences
- Platform owners (Edge, Apple Writing Tools) absorb basic correction, and free cloud correction is costly. Both favor a local model or a focused niche.

### Gaps
- Searches on Fixkey, Ginger, WhiteSmoke, Sapling and Wordtune found no shutdown evidence. Their current status was not verified. Absence here is not proof that no product failed.

## What do specific groups ask for?

### Takeaway
Multilingual writers need correction that handles mixed languages. Writers with dyslexia need context-aware word choice, but disagree about automatic replacement. Non-native writers value correction, and some want to keep their voice or learn. Evidence from Vietnamese writers is almost absent.

### Cited Findings
Multilingual
- One English word inside French text makes autocorrect switch language, "mis-correcting pretty much everything from that point onward"; the user reports trouble in Outlook on Windows and Safari on macOS — [HN, 2025-12-11](https://news.ycombinator.com/item?id=46233354)
- A combined two-language keyboard "just autocorrects incorrectly in two languages instead of one." (iOS) — [HN, 2026-02-14](https://news.ycombinator.com/item?id=47016099)
- "Both Grammarly and Harper only support English [...] LLMs could help cover a much wider range of languages." (user's claim) — [HN, 2025-06-21](https://news.ycombinator.com/item?id=44335861)
- LanguageTool preferred "if you need other languages or deal with multilingual documents"; self-hosted at work for sensitive documents — [HN, 2024-09-18](https://news.ycombinator.com/item?id=41576375)

Non-native English
- "English is not my first language. Grammarly greatly improved my English, even when I'm not using it." — [HN, 2022-02-25](https://news.ycombinator.com/item?id=30471091)
- "how do you know if the computer's suggestion is an improvement or a regression?" — [HN, 2022-02-25](https://news.ycombinator.com/item?id=30472910)
- Grammarly was "very distracting" and "forced me to remove that layer of personality from my texts" — [HN, 2026-03-09](https://news.ycombinator.com/item?id=47306797)
- A maker built TextWisely because of repeated copy and paste to ChatGPT for Slack, email and Jira (maker post) — [HN, 2025-12-07](https://news.ycombinator.com/item?id=46183195)

Dyslexia
- "all I wish for is a spellcheck that can use the context of the sentence to suggest words." Example: "thougt" becomes "thought" when "though" was meant — [HN, 2025-06-21](https://news.ycombinator.com/item?id=44338371)
- Prefers to choose: "I would rather right click and choose an option" — [HN, 2024-12-05](https://news.ycombinator.com/item?id=42323983)
- "Autocorrect just holds me back from being a better speller." — [HN, 2016-03-04](https://news.ycombinator.com/item?id=11222843)

Developers
- A Vim user wants keyboard shortcuts instead of clicking each suggestion, and import/export of rules — [HN, 2025-06-21](https://news.ycombinator.com/item?id=44333379)
- macOS Sequoia "autocorrects" a `.sql` extension to `.sql.s` in the Zed editor (issue title) — [GitHub issue](https://github.com/zed-industries/zed/issues/16969)

Vietnamese (product evidence only, no user opinion)
- Lynk Key (GPL-3.0, Mac and Windows, beta, 0 stars) stops changing a misspelled word "chứ không đoán thay bạn" (it does not guess for you). AI text goes out only on request or when typing stops in allowed apps — [GitHub](https://github.com/waynedevvn/LynkKey)
- Gau auto-fixes common mistypes such as "noà" to "nào", and warns of conflict with the system's own autocorrect (vendor) — [Gau](https://gau.io.vn/)
- OpenKey has an option that works around browser autocorrect in Chrome, Safari, Firefox and Excel (vendor) — [OpenKey](https://open-key.org/)

### Inferences
- A Vietnamese writer runs an input method that already rewrites keystrokes. A corrector must cooperate with it; vendor warnings show that conflict is a known problem.
- Mixed Vietnamese and English typing probably meets the same language-switch failure, but no Vietnamese user quote confirms this.

### Gaps
- No Vietnamese user request or complaint about desktop correction was found. Vietnamese communities (Tinh tế, Voz, Facebook groups) were not searched one by one.
- Developer and dyslexia evidence is a few comments each, almost all from HN. r/dyslexia was not read.
- Single comments show that a need exists, not how common it is.
