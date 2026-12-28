# 06. Next word

**What it does:** shows a grey guess of your next words. Tab accepts it. **Off by default.**

## Example

```
You typed:   Let me know if you
You see:     Let me know if you have any questions
                               └── grey ──┘
```

## Rules

1. Tab accepts all the grey text. Option+Tab accepts one word.
2. Any other key hides the guess and types as normal.
3. A fix is more important than a guess. If both exist, Tab takes the fix first.
4. **Practice mode pauses it.** If the app writes for you, you do not practice.
5. It guesses at most 5 words.
6. If the guess is slower than 300 ms, it is not shown.
7. It appears only at the end of a line, never in the middle of text.

## Done when

- It never slows down your typing.
- Turning it off stops all its work, not only the display.
