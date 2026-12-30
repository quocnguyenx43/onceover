# 03. Notch UI

**What it does:** one living mark beside the notch. It shows what the app thinks, and stays quiet when there is nothing to say.

**Feel:** calm, intelligent, fluid. The mark is the character: one line, drawn like handwriting. It moves slowly when quiet and comes alive when it works.

**Position:** the notch itself has no pixels. The black shape grows out of it, and the mark sits just to the right or below. It must not cover menu bar icons.

## States

```
Quiet       ╭──────╮            mark is small
            ╰──~───╯

Thinking    ╭──────────╮        light runs through the line
            ╰── ~ ─────╯

Found       ╭────────────╮      mark becomes a wave, shows a count
            ╰── ~  2 ────╯

Practice    ╭──────────────────────────────╮
            │ ~  I want to discuss         │
            │    "want" needs "to"         │
            ╰──────────────────────────────╯

Correct     ╭────────────╮      mark becomes a tick, then closes
            ╰──  ~ ✓  ───╯
```

```mermaid
stateDiagram-v2
    [*] --> Quiet
    Quiet --> Thinking: sentence ends
    Thinking --> Quiet: no mistake
    Thinking --> Found: mistake
    Found --> Practice: practice on
    Found --> Quiet: accepted or ignored
    Practice --> Correct: retyped
    Practice --> Quiet: Esc, or keep typing
    Correct --> Quiet: after 1 second
```

## Motion

| Change | Motion | Time |
| --- | --- | --- |
| Open or close | The notch stretches like liquid, with a light spring | 350 ms |
| Thinking | Light runs around the loop | Loop, until done |
| Text appears | Words fade in from left to right | 150 ms |
| Wrong letter | Small shake, letter turns red | 200 ms |
| Correct | The wave becomes a tick | 600 ms |

## Rules

1. Motion always means something. Nothing moves only for decoration.
2. It never takes keyboard focus, except when you retype in the notch or describe an idea.
3. It closes itself after 6 seconds without action.
4. No sound by default.
5. With Reduce Motion on, it uses simple fades.
6. In the Quiet state only the mark moves, slowly. This uses some battery, so **Less motion** in Settings stops it. The cost is not measured yet.
7. On a screen without a notch, it is a small pill at the top center.
8. With more than one screen, it moves to the screen of the text field that you type in. Before that, it is on the screen with a real notch.

## Click the mark

A click opens a menu with what you do while you write: jump to the mistake, practice on or off, Describe and write, mask, pause for 1 hour.

A click in another app closes the menu, Describe and write, the mask card, and a retype in the notch.

## Menu bar

The mark is also in the menu bar while the app runs. It is grey when nothing is checked. Its menu shows the state, the items of the notch menu, Stats, Words, Settings and Quit, and the version.

## Milestone

A new step in a [mission](04-dashboard.md) opens the notch for 7 seconds: the mark becomes a tick, and small lights fall from it. It waits until the notch is quiet, so it never covers a mistake.

## Look

The full rules, logo files and values are in the design system: [`design/README.md`](../../design/README.md). Clickable mock: [`design/mock/index.html`](../../design/mock/index.html).

| Part | Value |
| --- | --- |
| Mark | One line with round ends: a wave (the mistake), one loop (type it again), a tick (correct). Coral `#ff8f73`, white, mint `#8ff0c4` |
| Mark by state | Quiet: the full mark. Checking: an endless loop. Found: a wave. Retype: the wave straightens as you type. Correct: a tick |
| New mistake | One point of light goes from the wrong words to the mark. The notch opens when it arrives. Nothing moves when there is no mistake |
| Notch | Black, concave top corners, mark on the right when closed and on the left when open |
| Buttons | White pill for the main action, plain text for the others, small grey shortcut |
| Screen edge | A soft blurred light, only while you retype |
| First launch | No window. A transparent full-screen layer blurs the real desktop from the center, a 3D version of the mark floats there, then flies into the notch. **Skip intro** is always visible |

The moving desktop in the mock is the background of the mock, not a part of the app.
