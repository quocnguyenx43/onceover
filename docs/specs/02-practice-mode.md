# 02. Practice mode

**What it does:** takes you to the mistake and makes you type the correct words. This is the heart of the app.

**On or off:** one shortcut, or the mark menu.

## Example

```
You typed:   I want discuss the plan.
Notch:       ~  I want to discuss        "want" needs "to"
Cursor:      I [want discuss] the plan.   <- selected, ready to type over
You type:    want to discuss
Notch:       ~  Correct. Missing "to": 3 of 5 right the first time
```

## Flow

```mermaid
flowchart TD
    A["Mistake found"] --> B{"When to stop me"}
    B -- "Right away" --> C["Notch opens"]
    B -- "End of sentence" --> C
    B -- "When I press Jump" --> D["Wait, count in the notch"] --> C
    C --> E{"You"}
    E -- "press Jump" --> F["Cursor selects the wrong words"]
    E -- "keep typing" --> G["Notch closes, mistake stays underlined"]
    F --> H["You type the correct words"]
    H -- "match" --> I["Mark becomes a tick, cursor goes back"]
    H -- "wrong letter" --> J["Letter turns red in the notch"] --> H
    F -- "Esc" --> K["Original words come back"]
```

## Rules

1. The cursor never jumps by itself. You press Tab while the card is open, or the Jump key at any time. Otherwise you could lose what you are typing.
2. You type directly in your app, over the selected words. The notch shows your progress letter by letter.
3. Pasting the answer does not count as practice.
4. After a correct retype, the cursor returns to where you were.
5. Tab still fixes typos such as `teh`, and mistakes above your IELTS target. It does not fix a mistake that practice stops you for.
6. If an app cannot select text for us, you retype in the notch, and the app puts the result in place. This may be the normal way in Slack, Chrome and Notion.
7. **Right the first time** means no red letter and no Esc.

## How much help

| Level | The notch shows |
| --- | --- |
| Copy (default) | The full answer |
| Hint | The rule and the first letter |
| Test | Only "there is a mistake here" |

In Copy, you type exactly the shown words. In Hint and Test, any correct answer passes: the app checks your new sentence again.

When you retype the same kind of mistake right the first time, 5 times in a row, the app offers the next level. It does not change the level itself.

## IELTS band

You choose a target band. It decides which mistakes stop you. **It is a difficulty level, not a score.**

| Target | It stops you for |
| --- | --- |
| 5.5 | Verb tense, subject and verb agreement, missing `to` |
| 6.5 | Everything above, plus articles, prepositions, plurals |
| 7.5 | Everything above, plus phrasal verbs, collocations, word choice |

Mistakes above your target keep a thin underline and do not stop you. "No target" stops you for everything.

## Done when

- You can fix three mistakes in one Slack message with only the keyboard.
- Ignoring the notch never changes your text.
- Esc brings back the original words if you are still in the same field. Bold text and links may be lost, so the app does not start practice on text that contains them.
