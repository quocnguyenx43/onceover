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

## Targets and measurements

Measured on an M3 Mac with 16 GB, macOS 26.6.2, with version 0.1.0.

| What | Target | Measured |
| --- | --- | --- |
| AI check of one sentence | Under 700 ms | 0.27 s in the middle, 0.34 s for 9 of 10 |
| Replace words in another app | | 0.03 to 0.09 s |
| CPU when you do not type | Under 1% | About 0.1% |
| Memory of the app | Under 150 MB, without the Apple model | 162 MB |

Not measured yet: the delay of a key press, and the battery.

**The Apple model:** with 30 wrong and 27 correct sentences, it found 25 mistakes and changed 6 correct sentences. All 6 were style, such as "thx" to "thanks", so `ModelChecker.isOnlyStyle` drops those. The fast rules find most of the mistakes that the model misses. Longer tests with real writing are still needed.

## Where it works

| App | Read and underline | Fix and retype in place |
| --- | --- | --- |
| Native Mac text fields | Tested | Tested |
| Chrome, plain and rich text fields | Tested | Tested |
| Chrome, address bar | Read only: it does not tell where a word is | Not tested |
| Notes, Mail, Slack, Notion, the Claude app, Safari | Not tested | Not tested |

In a rich text field, Chrome does not count the breaks between paragraphs in its positions. `FocusedField` corrects this, and checks the selected words before it writes.

## Requirements

macOS 26 or later, Apple silicon, Apple Intelligence on. Without Apple Intelligence, the fast rules still work.
