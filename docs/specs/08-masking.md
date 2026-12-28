# 08. Masking

**What it does:** hides personal data before you paste text into an AI chat, then puts it back in the answer.

**Decision: a shortcut, not automatic.** Automatic masking can hide the wrong thing without you knowing. Tab already has two jobs. This is a proposal.

## Example

```
Select, press Mask:
  Call Nguyễn Minh Anh at 0912 345 678   →   Call [NAME_1] at [PHONE_1]

Select the AI answer, press Unmask:
  I will call [NAME_1] today             →   I will call Nguyễn Minh Anh today
```

## What it finds

| Sure (fixed patterns) | Not sure (needs AI) |
| --- | --- |
| Email, phone, citizen ID (CCCD), bank card, API key | Names, addresses, companies |

## Rules

1. It shows what it will hide first. You can add or remove items before it changes the text.
2. The list of real values stays in memory only. It is deleted after 1 hour, or when you quit.
3. The notch always says: **"Check it. Some data can be missed."**
4. Masking uses only fixed patterns and the Apple on-device model. It never uses a cloud model, even if you added a key.
5. Masking is not anonymity. The rest of the text can still identify a person.

## Done when

- Every pattern in the "Sure" column is found in a test set of invented examples.
- Unmask gives back exactly the original values.
