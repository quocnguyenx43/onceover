# Onceover design system

The rules and source files for the app, the landing page, social posts and all other channels.

**The idea in one line:** a mistake is a wave, you go around once and type it again, and it becomes a tick. The logo is that line, and every other part comes from it.

```mermaid
flowchart LR
    A["Wave: the mistake"] --> B["Loop: type it again"] --> C["Tick: correct"]
```

## Files

| Need | File |
| --- | --- |
| See it all on one page | [`index.html`](index.html) |
| Colors, type, shape, motion values | [`tokens.css`](tokens.css) |
| Logo, app icon, favicon, states | [`logo/`](logo/) |
| Background images, 2560 x 1440 | [`wallpaper/`](wallpaper/) |
| Social images, and the page that makes them | [`social/`](social/) |
| The working app mock | [`mock/index.html`](mock/index.html) |

Moving parts for the web are in the mock: the living logo in [`mark.js`](mock/mark.js), the 3D logo and full-screen intro in [`intro.js`](mock/intro.js), the sky and the point of light in [`fx.js`](mock/fx.js).

## Logo

| Place | Use |
| --- | --- |
| Black, night or the night sky | `mark-color.svg` |
| White, paper, ice, peach, mist | `mark-ink.svg`. The color mark has a white middle, so it disappears here |
| One color on a photo or a dark print | `mark-white.svg` |
| App stores, dock | `app-icon.svg` |

- Keep free space around it: one quarter of its width on each side.
- Smallest size: 18 px. Below 24 px, use a thicker line: `favicon.svg`.
- The states (`state-checking`, `state-mistake`, `state-correct`) show what the app does. Never use a state in place of the logo.
- Do not redraw, rotate, outline or fill it. Do not add a shadow to the flat mark. Do not change the direction of the colors: coral is always the start and mint is always the end.

## Color

| Color | Value | Meaning |
| --- | --- | --- |
| Coral | `#ff8f73` | A mistake, the start |
| White | `#ffffff` | The work in the middle |
| Mint | `#8ff0c4` | Correct, the end |
| Black | `#000000` | The notch |
| Ink | `#10162a` | Text on light |
| Sky | `wallpaper/` | The world behind the app |

1. Coral and mint have a meaning. Do not use them only for decoration.
2. The three-color line appears once in a view: the logo, or a progress line.
3. Coral and mint are for dark surfaces. On paper their contrast is 2.2 and 1.3, too low for text.
4. Text on the sky is white. The night sky is dark enough everywhere. On the day sky, use only the top third: below that the contrast goes down to 2.

## Type

- **App:** the system font of the Mac (SF Pro). Nothing to install.
- **Web and marketing:** Inter, weights 400 and 500. It is free to use everywhere and is close to SF Pro. Apple limits SF Pro to designs for its own platforms.
- Headlines: weight 500, tight letter spacing, sentence case, two lines at most.
- Do not use capital letters for labels, do not use a monospace font for decoration, and do not color one word in a headline.

## Shape

| Part | Rule |
| --- | --- |
| Main button | White pill on dark, ink pill on light. One in each view |
| Second button | Text only, no border |
| Shortcut | Small grey text in the button, no box |
| Notch card | Pure black. Mark on the left, one short title, one grey line, buttons on the right |
| List row | No lines between rows. The tick of the logo shows a chosen row, a short grey line shows one that is not |
| Glass and blur | Only for the first launch and floating bars |

## Motion

1. Motion always has a cause. No mistake, no movement.
2. One thing moves at a time. The point of light arrives, and then the notch opens.
3. Content comes into focus from a light blur, word by word. It does not slide or bounce.
4. The mark changes shape, it does not spin or pulse.
5. With Reduce Motion on, show the final state.

| Move | Value |
| --- | --- |
| Notch opens | Spring: stiffness 240, damping 26 |
| Content in, out | 500 ms, 170 ms |
| Between words | 55 ms |
| Point of light | 620 ms, one at a time |
| Easing | `cubic-bezier(.22, 1, .36, 1)` |

## Words

- Main line: **Write in any app. Get it right yourself.** Vietnamese: **Sai thì nó nhắc. Gõ lại cho đúng.**
- Second line: Onceover finds the mistake. You type it again, and it sticks.
- Short sentences, simple verbs, no exclamation marks, no emojis.
- Say what happens: "Retype", "Hide 4 details?". Do not say "magic", "supercharge" or "AI-powered".
- Be honest about limits: "Check it. Some data can be missed."
- An IELTS band is a difficulty level. Never promise a score.

## By channel

| Channel | Background | Main picture |
| --- | --- | --- |
| Landing page, first screen | Moving sky from `fx.js` | The 3D mark, then the notch fixing one real sentence |
| Landing page, other sections | Night or paper | One working part of the app in each section, not a picture of it |
| Social image | `wallpaper/night.jpg` | The notch card with one real mistake |
| Short video | The first launch, or one full fix | Wave, loop, tick. End on the logo |
| App Store, Product Hunt | Night | `app-icon.svg` |

To make a new social image, open `social/card.html` at the size you need and take a screenshot. The layout adapts to wide, square and tall.

## Not decided

- There is no drawn wordmark yet: use the mark with the name in Inter 500.
