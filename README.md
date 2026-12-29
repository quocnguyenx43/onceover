<img src="design/logo/app-icon-1024.png" width="96" alt="">

# Onceover

Write in any app. Get it right yourself.

Onceover underlines your English mistakes in any Mac app. You type the correct words yourself, so you stop making the same mistake.

![The notch shows the correct words](design/social/wide-1200x630.png)

## What it does

| You | Onceover |
| --- | --- |
| Type `teh plan` | Underlines it. Tab gives `the plan` |
| Type `She has went home.` | Shows `went` in the notch. Press Tab, and type it over the wrong words |
| Send a message with a mistake | Never delays Return. It offers the sentence once, after the message is gone |
| Press ⌃⌥Space and describe an idea, also in Vietnamese | Writes a short English message at your cursor |
| Press ⌃⌥M before you paste into an AI chat | Hides names, emails, phone numbers and keys, and puts them back later |

It also counts your most common mistakes, and keeps a list of words that you want to use more.

**Your text stays on your Mac.** The checks are [Harper](https://github.com/Automattic/harper) and Apple's on-device model. There is no account, no analytics and no network connection.

## Install

You need macOS 26, Apple silicon, and Apple Intelligence for the harder grammar checks and for writing.

1. Download the `.dmg` from [Releases](https://github.com/quocnguyenx43/onceover/releases), and drag Onceover to Applications. Or use Homebrew:
   ```sh
   brew tap quocnguyenx43/onceover https://github.com/quocnguyenx43/onceover
   brew install --cask onceover
   ```
2. Open it. The app is not notarized by Apple yet, so macOS blocks it the first time. Go to System Settings, Privacy & Security, and click **Open Anyway**.
3. Allow **Accessibility** when it asks. The app needs it to read the text field that you write in, and to write the fix.

After an update, macOS can ask for Accessibility again: remove Onceover from the list, and add it again.

## Build

You need the Command Line Tools for Xcode 26 and [Rust](https://rustup.rs).

```sh
make test     # the text engine
make app      # dist/Onceover.app
make dmg      # dist/Onceover-<version>.dmg
make preview  # every screen as a PNG file, in dist/preview
```

## Files

| Path | Content |
| --- | --- |
| `Sources/OnceoverCore` | Rules, checker, retype, statistics, masking. No user interface |
| `Sources/Onceover/Access` | Reads and writes text in other apps, and listens to keys |
| `Sources/Onceover/App` | Decides what happens when |
| `Sources/Onceover/Notch`, `Overlay`, `Windows` | Everything you see |
| `harper` | The Rust library around Harper |
| `docs/specs` | What the app must do, one file for each topic |
| `design` | The design system, and a clickable mock |
| `site` | The landing page. `make site` puts it in `dist/site`, and `make deploy` puts it on [the web](https://getonceover.pages.dev) |
| `functions` | Counts the visits and downloads of the landing page: a day and a number, nothing about the person. `make stats` shows them |
