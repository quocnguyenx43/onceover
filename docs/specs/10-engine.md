# 10. Engine

## Is it Rust?

**Partly.** The fast rules use [Harper](https://github.com/Automattic/harper), an English grammar checker written in Rust (Apache-2.0). The app and the notch use Swift, because macOS text access and fluid motion are native there.

Rust does not make the whole app light. The AI model costs far more time and memory than the code around it.

## Parts

```mermaid
flowchart LR
    A["Any app"] <-->|"macOS Accessibility"| B["Reader and writer (Swift)"]
    B --> C["Fast rules: Harper (Rust)"]
    B --> D["AI model: Apple on-device"]
    C --> E["Mistake list"]
    D --> E
    E --> F["Underlines"]
    E --> G["Notch (SwiftUI)"]
    E --> H["History (SQLite)"]
```

| Part | Job | When it runs |
| --- | --- | --- |
| Fast rules | Typos, simple grammar | After a short pause |
| AI model | Harder grammar, word choice, the short reason | When a sentence ends, or after a 1 second pause |

If both find the same mistake, the fast rule wins.

## Targets

These are targets, not measurements. Test on an M3 Mac with 16 GB.

| What | Target |
| --- | --- |
| Delay added to a key press | None you can feel, under 5 ms |
| Fast rules after a pause | Under 50 ms |
| AI check of one sentence | Under 700 ms |
| CPU when you do not type | Under 1% |
| Memory of the app | Under 150 MB, without the Apple model |

The Apple model belongs to macOS. It uses memory too, but the app does not load its own copy.

## Step 0: test before building

**The 5 apps:** Notes, Mail, Slack in Chrome, Notion in Chrome, and the Claude app. Slack and Notion are tested in Chrome because their Mac apps are not installed. Plan: [step 0](../plans/2026-12-28-step-0-test.md).

| Question | Test | Pass |
| --- | --- | --- |
| Can we read and underline text? | The 5 apps | 4 of 5 apps |
| Can we select text and return the cursor? | The 5 apps | No pass mark. It decides where you retype: in the app or in the notch |
| Is the model fast enough in the background? | 200 sentences in 1 hour, while another app is in front | Half under 700 ms, no refused requests |
| Does the model find real mistakes? | 60 sentences with one known mistake | Finds 45 or more |
| Does it leave good text alone? | 60 correct sentences, 20 of them mixed with Vietnamese | Marks 3 or fewer |

**The background test matters.** This app is almost never in front, and Apple may limit its model for background apps. This is not confirmed.

If a test fails:

- **Model:** test Qwen3 4B and Gemma 4 E2B with the same sentences. If both fail, stop and decide again.
- **Apps, 2 or 3 of 5 pass:** build for those apps only.
- **Apps, 0 or 1 pass:** stop. The idea does not work this way.

## Requirements

macOS 26 or later, Apple silicon, Apple Intelligence on. Without Apple Intelligence, the fast rules still work.
