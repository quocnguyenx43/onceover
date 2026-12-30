# 01. Check and fix

**What it does:** finds typos and grammar mistakes while you write, underlines them, and fixes one when you press Tab.

## Example

| You typed | Underline | Tab gives |
| --- | --- | --- |
| `teh meeting` | red, typo | `the meeting` |
| `I want discuss` | blue, grammar | `I want to discuss` |
| `look forward to meet you` | blue, grammar | `look forward to meeting you` |
| `mai họp nhé, send me the file` | none | nothing changes |

## Flow

```mermaid
flowchart LR
    A["You type"] --> B["Short pause"]
    B --> C["Fast rules: typos, simple grammar"]
    C --> D["Sentence ends, or 1 second pause"]
    D --> E["AI model: harder grammar"]
    C --> F["Underline"]
    E --> F
    F --> G{"You press"}
    G -- Tab --> H["Fixed"]
    G -- Esc --> I["Ignored"]
    G -- "keep typing" --> J["Underline stays"]
```

## Rules

1. Nothing changes without a key press.
2. The word under the cursor is not checked until you finish it.
3. One mistake is **active** at a time: the newest one. It has a brighter underline and a small `Tab` hint.
4. After Tab, the next mistake in the same sentence becomes active.
5. Each fix is the smallest change. It never rewrites your style.
6. Backspace right after a fix brings the old words back. Cmd+Z also works in most apps, but some apps do not record our change.
7. Before it writes, it checks that the text, app and cursor are the same as when it found the mistake. If not, it does nothing.
8. Hover over an underline to see one short reason, **Add to dictionary** and **Not a mistake**.

## Chat apps: Enter sends the message

In Slack, Enter sends the text and clears the field, so a check at the end of the sentence can be too late.

1. The app also checks when you pause for about 1 second.
2. It never blocks or delays Enter.
3. If you send a message with a mistake, practice mode still offers that sentence in the notch. The sent message does not change.

## The Tab key

Tab already moves between fields and indents text, so the app takes it only when a hint is visible.

| Situation | Tab does |
| --- | --- |
| A fix is active, found in the last 5 seconds | Accepts the fix |
| Practice mode is on, and the mistake is one it stops you for | Starts the retype while the notch shows the card, for 6 seconds. It never writes the answer ([02](02-practice-mode.md)) |
| No fix, but a next word is shown | Accepts the word ([06](06-next-word.md)) |
| Anything else | Normal Tab |

An older underline still works: click it, or press the jump shortcut, and it becomes active again.

## When an app gives less access

| The app lets us | You get |
| --- | --- |
| Read text and know where it is on screen | Underlines in the text |
| Read text, but not know where a word is (the address bar of Chrome) | No underline. The `Tab` hint shows the wrong word and the fix, below the field. It is inside the bottom edge of a large field, and below the notch if the app does not tell where the field is |
| Not read text | The mark is grey: not available here |

Always off: password fields. Off by default: terminals and code editors. Google Docs needs its accessibility mode, so release 1 does not promise it.

## Done when

- The four examples above work in every app that passed step 0 ([10](10-engine.md)).
- Tab still works normally in a web form with no hint visible.
- Typing with Telex shows no lost or doubled letters.
