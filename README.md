<div align="center">

<img src="design/logo/app-icon-1024.png" width="112" alt="The Onceover logo">

# Onceover

**Write in any app. Get it right yourself.**

Onceover pairs with you on your English mistakes while you write on your Mac.<br>You type the correct words yourself, so you learn to stop making them.

[**Download for Mac**](https://getonceover.pages.dev) &nbsp;·&nbsp; [How it works](#how-it-works) &nbsp;·&nbsp; [Features](#features) &nbsp;·&nbsp; [Privacy](#privacy) &nbsp;·&nbsp; [Build](#build)

<sub>macOS 26 or later · Apple silicon · 5 MB</sub>

<img src="design/social/wide-1200x630.png" alt="The notch shows the correct words: forward to meeting. Write in any app. Get it right yourself.">

</div>

## How it works

You write `I look forward to meet you.`

<table>
<tr>
<td width="35%"><b>1. A wave</b><br>The notch shows the correct words, and why.</td>
<td width="65%"><img src="design/readme/1-find.png" alt="The notch shows forward to meeting, and the reason"></td>
</tr>
<tr>
<td width="35%"><b>2. You type it again</b><br>In your own app, over the wrong words.</td>
<td width="65%"><img src="design/readme/2-retype.png" alt="The words fill in while you type them"></td>
</tr>
<tr>
<td width="35%"><b>3. A tick</b><br>You got it right yourself.</td>
<td width="65%"><img src="design/readme/3-correct.png" alt="The wave is now a tick"></td>
</tr>
</table>

A simple typo is faster: `teh plan` gets a red underline, and <kbd>Tab</kbd> makes it `the plan`. Nothing changes without a key press.

## Features

<table>
<tr>
<td width="50%" valign="top">

### Describe and write

Press <kbd>⌃</kbd><kbd>⌥</kbd><kbd>Space</kbd> and say what you want in your own language. You get a short English message, and you read it before it goes into the app.

`xin nghỉ thứ 6, lịch sự, ngắn`

</td>
<td width="50%"><img src="design/readme/write.png" alt="Hi Anna, could I take this Friday off? I'll finish the report before then."></td>
</tr>
<tr>
<td width="50%" valign="top">

### Hide personal data

Press <kbd>⌃</kbd><kbd>⌥</kbd><kbd>M</kbd> before you send text to an AI chat. Names, emails, phone numbers and keys become tags such as `[NAME_1]`. Press it again on the answer to get the real values back, for up to 1 hour.

Always check the list: some data can be missed.

</td>
<td width="50%"><img src="design/readme/mask.png" alt="A list of the details to hide, with a tick beside each one"></td>
</tr>
<tr>
<td width="50%" valign="top">

### Missions

Four goals: words checked, retypes right the first time, days of writing, and mistakes left behind. A new step shows in the notch. No mission rewards a mistake.

</td>
<td width="50%"><img src="design/readme/milestone.png" alt="1,000 words checked. Congratulations. Next: 5,000"></td>
</tr>
</table>

### See if you improve

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="design/readme/stats-dark.png">
  <img src="design/readme/stats-light.png" alt="Stats: mistakes per 100 words for each week, missions, and your most common mistakes">
</picture>

<sub>The pictures show sample data.</sub>

### Also

- **Three help levels:** see the answer, see only a hint, or find the mistake alone.
- **An IELTS target:** choose which mistakes stop you.
- **Sent too early?** Onceover never delays Return. It offers the sentence once, after the message is gone.
- **Your words:** a dictionary for names, and a list of words that you want to use more.

## Shortcuts

| Keys | Action |
| --- | --- |
| <kbd>Tab</kbd> | Accept the fix, or start to retype. Only while a hint is visible |
| <kbd>Esc</kbd> | Ignore it |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>J</kbd> | Jump to the mistake |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>P</kbd> | Turn practice mode on or off |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>Space</kbd> | Describe and write |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>M</kbd> | Hide personal data, or bring it back |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>V</kbd> | Save the selected word |

You can change the <kbd>⌃</kbd><kbd>⌥</kbd> shortcuts in Settings. The menu bar icon opens Stats, Words and Settings.

## Install

1. [Download Onceover](https://getonceover.pages.dev), and drag it to Applications.
2. Open it. macOS blocks it the first time, because the app is not notarized by Apple yet. Go to **System Settings > Privacy & Security**, and click **Open Anyway**.
3. Allow **Accessibility** when it asks. The app needs it to read the text field that you write in, and to write the fix.

The harder grammar checks, and Describe and write, need Apple Intelligence. Typos and simple grammar work without it.

> [!TIP]
> After an update, the icon in the menu bar can stay grey. Remove Onceover from the Accessibility list, and add it again.

## Where it works

| Apps | State |
| --- | --- |
| Native Mac text fields, and text boxes in Chrome | Tested |
| The address bar of Chrome | No underline, because Chrome does not tell where the words are. The fix shows below the bar |
| Notes, Mail, Slack, Notion, Safari | Not tested yet |
| Terminals and code editors | Off. You can turn them on in Settings |
| Password fields | Never read |

## Privacy

**Your text stays on your Mac.** [Harper](https://github.com/Automattic/harper) and Apple's on-device model do the checks. The app has no account, no analytics and no network connection.

It saves your mistakes and their fixes in a file that only you can read. Full sentences are saved only if you turn that on. You can delete all of it in Stats.

The website counts visits and downloads: a day and a number, nothing about the person.

## Build

You need the Command Line Tools for Xcode 26 and [Rust](https://rustup.rs).

```sh
make test     # the text engine
make app      # dist/Onceover.app
make dmg      # dist/Onceover-<version>.dmg
make preview  # every screen as a PNG file, in dist/preview
```

<details>
<summary><b>What is in each folder</b></summary>
<br>

| Path | Content |
| --- | --- |
| `Sources/OnceoverCore` | Rules, checker, retype, statistics, missions, masking. No user interface |
| `Sources/Onceover/Access` | Reads and writes text in other apps, and listens to keys |
| `Sources/Onceover/App` | Decides what happens when |
| `Sources/Onceover/Notch`, `Overlay`, `Windows` | Everything you see |
| `harper` | The Rust library around Harper |
| `docs/specs` | What the app must do, one file for each topic |
| `design` | The design system, a clickable mock, and the pictures on this page |
| `site` | The landing page. `make site` puts it in `dist/site`, and `make deploy` puts it on [the web](https://getonceover.pages.dev) |
| `functions` | Counts the visits and downloads of the landing page. `make stats` shows them |

</details>

---

<div align="center">
<sub>© 2026 <a href="https://quocnguyenx43.vercel.app">Quoc Nguyen</a>. Released under the <a href="LICENSE">MIT License</a>. Includes Harper, under the Apache License 2.0: see <a href="THIRD_PARTY.md">THIRD_PARTY.md</a>.</sub>
</div>
