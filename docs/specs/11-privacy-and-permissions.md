# 11. Privacy and permissions

**Promise:** your text stays on your Mac. From release 3 you can add your own cloud key, and only then does text leave it.

## What it touches

| Data | Used for | Saved? |
| --- | --- | --- |
| Text in the field where you type | Finding mistakes | No |
| The wrong words and the fix | Dashboard | Yes, on this Mac |
| App name and time of the mistake | Dashboard | Yes, on this Mac |
| Full sentences | Your own examples in the dashboard | Only if you turn it on |
| Password fields | Nothing | Not read, if macOS marks the field as a password. A web page that shows the password as normal text can look like any other field |

## Permission

It needs **Accessibility**, to read text, select it and write the fix. This is a strong permission: macOS warns that such an app can read what you type.

From macOS 27.3, new apps of this kind need a stronger permission called **System & App Protection Override**. The first screen must explain why, in one sentence, before macOS asks.

## Rules

1. No account. No analytics.
2. The mark shows a small cloud when text goes to a cloud model.
3. You can block any app in Settings.
4. **Pause for 1 hour** stops all reading.
5. Delete all history means the file is removed.

## Telex and other typing tools

Vietnamese input tools change letters behind the cursor. To avoid a conflict:

- The app writes only when you press a key for it.
- It waits until the word is finished.
- It skips Vietnamese words and sentences.

Turn off other correction apps, such as Grammarly, in the same text fields.

## Distribution

Release 1 is built and installed on your own Mac only. A public download needs signing, Apple notarization, a permission guide and more app tests. Decide that later.
