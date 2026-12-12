#!/usr/bin/env python3
"""Find YouTube videos that beat their own channel's usual views.

Score = video views / median views of the channel's latest videos.
A score of 3 means three times what that channel normally gets.
Needs only yt-dlp on PATH: no API keys, no accounts.

Usage:
    outliers.py "claude code" "ai agents" --days 30 --min-score 2 --limit 30
    outliers.py "claude code" --json
"""

import argparse
import json
import statistics
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import quote_plus

# YouTube search filters: upload date window + videos only.
DATE_FILTERS = [(1, "EgQIAhAB"), (7, "EgQIAxAB"), (31, "EgQIBBAB"), (366, "EgQIBRAB")]
CHANNEL_SAMPLE = 30  # latest videos used for the channel median


def ytdlp(url, count):
    """Flat metadata for up to `count` entries of a YouTube list page."""
    out = subprocess.run(
        ["yt-dlp", "--flat-playlist", "--dump-json", "--playlist-end", str(count), url],
        capture_output=True, text=True,
    )
    return [json.loads(line) for line in out.stdout.splitlines() if line.strip()]


def search_url(keyword, days):
    # The smallest YouTube window that covers `days`; past a year, no date filter.
    sp = next((code for limit, code in DATE_FILTERS if days <= limit), "EgIQAQ")
    return f"https://www.youtube.com/results?search_query={quote_plus(keyword)}&sp={sp}"


def channel_median(channel_id):
    views = [v["view_count"] for v in ytdlp(
        f"https://www.youtube.com/channel/{channel_id}/videos", CHANNEL_SAMPLE)
        if v.get("view_count")]
    return statistics.median(views) if views else None


def score(views, median):
    return round(views / median, 2) if views and median else 0.0


def find(keywords, days, limit, min_score):
    videos = {}
    for keyword in keywords:
        for v in ytdlp(search_url(keyword, days), limit):
            if v.get("channel_id") and v.get("view_count"):
                videos[v["id"]] = v
    channels = {v["channel_id"] for v in videos.values()}
    with ThreadPoolExecutor(max_workers=8) as pool:
        medians = dict(zip(channels, pool.map(channel_median, channels)))
    rows = []
    for v in videos.values():
        median = medians.get(v["channel_id"])
        s = score(v["view_count"], median)
        if s >= min_score:
            rows.append({
                "score": s, "views": v["view_count"], "channel_median": median,
                "title": v.get("title"), "channel": v.get("channel"),
                "duration": v.get("duration"), "url": v.get("url"),
            })
    return sorted(rows, key=lambda r: r["score"], reverse=True)


def markdown(rows):
    lines = ["| Score | Views | Channel median | Title | Channel |", "| --- | --- | --- | --- | --- |"]
    for r in rows:
        title = (r["title"] or "").replace("|", "/")
        lines.append(f"| {r['score']} | {r['views']:,} | {int(r['channel_median']):,} "
                     f"| [{title}]({r['url']}) | {r['channel']} |")
    return "\n".join(lines)


def self_test():
    assert score(3000, 1000) == 3.0
    assert score(0, 1000) == 0.0 and score(500, None) == 0.0
    assert "sp=EgQIBBAB" in search_url("a b", 30) and "a+b" in search_url("a b", 30)
    assert search_url("x", 400).endswith("sp=EgIQAQ")
    print("self-test ok")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("keywords", nargs="*", help="search terms, one per argument")
    p.add_argument("--days", type=int, default=30, help="upload window (default 30)")
    p.add_argument("--limit", type=int, default=30, help="search results per keyword (default 30)")
    p.add_argument("--min-score", type=float, default=2.0, help="minimum score (default 2)")
    p.add_argument("--json", action="store_true", help="print JSON instead of a Markdown table")
    p.add_argument("--self-test", action="store_true", help=argparse.SUPPRESS)
    args = p.parse_args()
    if args.self_test:
        return self_test()
    if not args.keywords:
        p.error("give at least one keyword")
    rows = find(args.keywords, args.days, args.limit, args.min_score)
    print(json.dumps(rows, indent=2, ensure_ascii=False) if args.json else markdown(rows))
    if not rows:
        print("No outliers found; try a lower --min-score or more --days.", file=sys.stderr)


if __name__ == "__main__":
    main()
