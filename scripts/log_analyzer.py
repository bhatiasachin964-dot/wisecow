#!/usr/bin/env python3
"""Summarise an Apache/Nginx access log (common or combined format)."""
import argparse
import gzip
import re
import sys
from collections import Counter

LINE = re.compile(r'^(?P<ip>\S+) \S+ \S+ \[[^\]]+\] "(?P<req>(?:[^"\\]|\\.)*)" (?P<status>\d{3}) (?P<size>\d+|-)')


def analyze(lines):
    ips, pages, statuses, missing = Counter(), Counter(), Counter(), Counter()
    total = bad = sent = 0
    for line in lines:
        m = LINE.match(line)
        if not m:
            bad += 1
            continue
        total += 1
        parts = m["req"].split()
        path = parts[1] if len(parts) >= 2 else "(malformed)"
        ips[m["ip"]] += 1
        pages[path] += 1
        statuses[m["status"]] += 1
        if m["status"] == "404":
            missing[path] += 1
        if m["size"] != "-":
            sent += int(m["size"])
    return total, bad, sent, ips, pages, statuses, missing


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("logfile", help="access log (.gz supported)")
    ap.add_argument("-n", "--top", type=int, default=10)
    args = ap.parse_args()
    opener = gzip.open if args.logfile.endswith(".gz") else open
    try:
        with opener(args.logfile, "rt", errors="replace") as f:
            total, bad, sent, ips, pages, statuses, missing = analyze(f)
    except OSError as e:
        sys.exit(f"Cannot read log: {e}")

    print(f"Requests: {total}   Unparsed lines: {bad}   Bytes sent: {sent}")
    print(f"404 errors: {statuses['404']}")
    for title, data in (("Status codes", statuses), ("Most requested pages", pages),
                        ("Top IP addresses", ips), ("Top 404 paths", missing)):
        print(f"\n{title}:")
        for key, count in data.most_common(args.top):
            print(f"  {count:>7}  {key}")


if __name__ == "__main__":
    main()
