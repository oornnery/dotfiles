---
name: content-outliers
description: Find posts and videos that performed far above their creator's usual numbers, for content research in a niche. Use when the user asks for outliers, viral videos or posts in a niche, what is working for a topic, or content ideas backed by numbers. Today it reads YouTube; TikTok, Instagram and X are planned.
---

# Content outliers

Platforms: YouTube today. TikTok, Instagram and X come later, with the same score:
the piece's numbers divided by the creator's usual numbers.

An outlier is a video with many more views than its channel usually gets. Score =
video views / median views of the channel's latest 30 videos. A big channel with a big
number is not an outlier; a small channel with 10x its normal views is.

Runs on `yt-dlp` only. No API keys, no accounts, nothing written to disk.

## Run

```bash
python3 scripts/outliers.py "claude code" "ai agents" --days 30 --min-score 2
```

| Flag | Default | Meaning |
| --- | --- | --- |
| `--days` | 30 | Upload window. Maps to YouTube's filters: 1, 7, 31 or 366 days |
| `--limit` | 30 | Search results per keyword |
| `--min-score` | 2 | Keep videos at or above this score |
| `--json` | off | JSON instead of a Markdown table |

Search in the language of the audience: a Portuguese niche needs Portuguese keywords.

## After the table

- Read the top titles and thumbnails for the pattern: the promise, the format, the length.
- For the transcript of one video:
  `yt-dlp --skip-download --write-auto-subs --sub-langs "en.*,pt.*" --sub-format vtt -o "%(id)s" <url>`
  in a scratch folder, then read the `.vtt`.
- Save the result to the notes folder as Markdown when the user wants to keep it.

## Limits

- The channel median uses the `/videos` tab, so Shorts are not in the baseline.
- Search results depend on YouTube's ranking and the machine's region.
- Each new channel costs one extra `yt-dlp` call; 30 results take about a minute.
