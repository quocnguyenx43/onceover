# Onceover for macOS: spec

**One line:** it underlines your English mistakes in any app, and helps you stop making them.

**Why:** you want to practice writing and write more correctly. An app that silently fixes everything teaches you nothing.

## One sentence, two modes

You type in Slack: `Yesterday i has went to the office.`

| Mode | What happens |
| --- | --- |
| **Normal** | `has went` gets an underline. Press Tab, and it becomes `went`. |
| **Practice** | The notch shows `went`. You press Jump, the cursor selects `has went`, and you type it yourself. |

## Spec files

| File | What it covers | Release |
| --- | --- | --- |
| [01-check-and-fix.md](01-check-and-fix.md) | Underline, Tab to accept | 1 |
| [02-practice-mode.md](02-practice-mode.md) | Jump, retype, IELTS band | 1 |
| [03-notch-ui.md](03-notch-ui.md) | Notch, mark, motion | 1 |
| [04-dashboard.md](04-dashboard.md) | Your most common mistakes | 2 |
| [05-dictionary-and-vocab.md](05-dictionary-and-vocab.md) | Words to ignore, words to learn | 1 and 2 |
| [06-next-word.md](06-next-word.md) | Next word prediction | 3 |
| [07-describe-and-write.md](07-describe-and-write.md) | Describe an idea, get text | 3 |
| [08-masking.md](08-masking.md) | Hide personal data before you share text | 4 |
| [09-settings.md](09-settings.md) | All settings and shortcuts | 1 |
| [10-engine.md](10-engine.md) | Language, AI model, speed, memory | 1 |
| [11-privacy-and-permissions.md](11-privacy-and-permissions.md) | What it reads, stores and sends | 1 |

## Build order

```mermaid
flowchart LR
    S["0. Test: can we read 5 apps? Is the Apple model good enough?"] --> A["1. Underline, Tab, Practice, Notch"]
    A --> B["2. Dashboard, Vocab"]
    B --> C["3. Next word, Describe and write"]
    C --> D["4. Masking"]
```

Release 1 is useful alone. Step 0 can change the engine choice, so it comes first.

## Who it is for

One person first: the author. It must work well in the apps you write in every day. A public release is a later decision.

## Goals

- You make fewer repeated mistakes each month. The dashboard shows it.
- It works in the apps where you write every day.
- You forget that it is running until it helps you.

## Non-goals

- Silent correction. Nothing changes without your key press.
- Vietnamese correction. Vietnamese text is left alone.
- An official IELTS score.
- Windows, Linux or phones, for now.

## It fails if

- It underlines correct text so often that you turn it off.
- It breaks Tab, Telex or your text.
- It feels heavy.

## Approaches

| Approach | Good | Bad |
| --- | --- | --- |
| **A. Apple on-device model** plus fast rules | Light, private, free, no model download | Quality is not proven. Needs macOS 26 and Apple Intelligence |
| B. Own local model (Gemma or Qwen) | Private, you choose the model | About 1 to 3.5 GB more to load |
| C. Cloud model | Best quality | Sends your text away, costs money |

**Choice: A.** It is the lightest, and the cheapest to test. The engine sits behind one interface, so B can replace A if step 0 fails.

## Similar apps

No app found does all of this together: every app, retype in place, IELTS band and a notch.

- [English Coach for Claude Code](https://github.com/jafarimehrshad/claude-code-english-coach): retype and IELTS band, but only in Claude Code.
- [EnglishNudge](https://englishnudge.com/): any Mac app, quizzes from your mistakes, no retype in place.
- [caret-coach](https://github.com/sarcx/caret-coach): explains and counts mistakes. No license, so do not copy its code.
- [TextWarden](https://github.com/PhilipSchmid/textwarden) (Apache-2.0): a good reference for reading and underlining text in many Mac apps.

More: [research report](../research/system_wide_ai_typing_correction.md).
