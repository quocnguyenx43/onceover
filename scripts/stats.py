"""Prints visits and downloads for each day. Reads the JSON of `wrangler d1 execute --json`."""
import collections
import json
import sys

days = collections.defaultdict(collections.Counter)
for row in json.load(sys.stdin)[0]["results"]:
    days[row["day"]][row["name"]] += row["count"]

versions = sorted({name for day in days.values() for name in day if name != "visit"})
print(f"{'day':12}{'visits':>8}{'downloads':>11}  " + "  ".join(versions))
total = collections.Counter()
for day, counts in sorted(days.items()):
    total += counts
    print(f"{day:12}{counts['visit']:>8}{sum(counts[v] for v in versions):>11}  " + "  ".join(f"{counts[v]:>{len(v)}}" for v in versions))
print(f"{'total':12}{total['visit']:>8}{sum(total[v] for v in versions):>11}")
