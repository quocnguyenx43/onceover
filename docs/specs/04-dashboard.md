# 04. Dashboard

**What it does:** shows what you get wrong most, and if you are improving.

## Screen

```
This week                                   1 240 words checked
┌───────────────┬───────────────┬──────────────────────────────┐
│ Typos      18 │ Grammar    27 │ Mistakes per 100 words  3.6  │
│               │               │ last week 4.4  ↓             │
└───────────────┴───────────────┴──────────────────────────────┘

Top typos              Top grammar             Top phrasal verbs
teh → the         9    Missing "to"      11    look forward to meet → meeting  4
recieve → receive 4    Verb tense         8    depend of → depend on           3
wich → which      3    Articles           5    discuss about → discuss         2

Practice: 14 retyped, 11 right the first time
```

## What it counts

| Number | Meaning |
| --- | --- |
| Typos | Misspelled words, by word |
| Grammar | Mistakes by type: tense, articles, prepositions, agreement, missing `to`, plurals |
| Phrasal verbs and fixed phrases | Wrong word with a verb, by phrase |
| Mistakes per 100 words | The main number. It is fair on busy and quiet days |
| Practice | How many you retyped, and how many were right the first time |

## Missions

Four goals over all time, each with a bar to the next step. A new step shows once in the notch ([03](03-notch-ui.md)).

| Mission | Counts |
| --- | --- |
| Words checked | Words in checked sentences |
| Right the first time | Retypes without a wrong letter |
| Days of writing | Days with at least one checked sentence. A day off takes nothing away |
| Mistakes left behind | Mistakes that you made 3 times or more, and then not again for 2 weeks and 500 words |

The steps are in `Sources/OnceoverCore/Mission.swift`. No mission rewards a mistake.

## Rules

1. One mistake counts once, even if you see it many times.
2. "Not a mistake" and dictionary words do not count.
3. Text from [Describe and write](07-describe-and-write.md) does not count. You did not write it.
4. Click a row to see the wrong words, the fix, and when it happened. You see full sentences only if you turned on **Save sentences**.
5. Release 1 already records the numbers, so release 2 starts with real data.
6. Views: week, month, all time.
7. One button deletes all history.

## Done when

- After one day of use, the top 3 lists match what you really typed.
