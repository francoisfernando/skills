---
name: youtube-transcript
description: Fetch the transcript / captions of a YouTube video from its URL — for summarizing, digesting into notes, or quoting spoken content. Use whenever you have a YouTube link and need what was said in it, and especially when the obvious routes fail: the in-app / headless browser blocks youtube.com, transcript websites (youtubetranscript.com, youtubetotranscript.com) return 403, and WebFetch on the watch URL returns navigation chrome instead of captions. Method: pull auto-captions with `uvx yt-dlp` and clean the VTT into plain text; get title/author from the oembed endpoint.
---

# YouTube transcript

Getting a YouTube video's spoken content is a recurring need (summarize, digest into a knowledge base, quote a claim) and the intuitive routes all dead-end:

- **In-app / headless browser** — `youtube.com` navigation is often denied by browsing policy.
- **Transcript sites** (`youtubetranscript.com`, `youtubetotranscript.com`, …) — return **403** to server-side fetchers.
- **WebFetch on the watch URL** — returns footer/nav chrome (sometimes localized), never the captions.

What works reliably is `yt-dlp` pulling the auto-generated captions, run ephemerally via `uvx` so nothing needs installing.

## Recipe

Work in a scratch dir. Substitute the 11-char video id (the `v=` param).

### 1. Confirm title + author (optional, but cheap and robust)

The oembed endpoint returns clean metadata even when the page itself is blocked:

```bash
curl -s 'https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=VIDEO_ID&format=json'
```

`{ "title": …, "author_name": … }`. (WebFetch on the same URL works too.)

### 2. Pull the captions

```bash
uvx yt-dlp --skip-download --write-auto-subs --write-subs \
  --sub-lang "en.*" --sub-format vtt \
  -o 'vid.%(ext)s' 'https://www.youtube.com/watch?v=VIDEO_ID'
```

- `--write-auto-subs` gets the ASR track (most videos have this even with no human captions); `--write-subs` adds any human ones. `--sub-lang "en.*"` grabs `en`, `en-en`, `en-orig`, etc. — swap the prefix for other languages.
- This writes several `vid.en*.vtt` files. **Use the largest one** (usually `vid.en-orig.vtt`, the raw ASR track with word-level timing) — it's the most complete. The smaller `en` / `en-en` files are the same content re-segmented and also fine.
- Ignore these harmless warnings: *"No supported JavaScript runtime"* (captions still download), *"ffmpeg not found"* (only needed for media, not subs), *"use impersonation … no impersonate target"* (the download still succeeds).

### 3. Clean the VTT into plain prose

The raw VTT is full of timestamps, inline `<…>` timing tags, and rolling-caption
duplicate lines. [`scripts/clean_vtt.py`](scripts/clean_vtt.py) strips them and dedups:

```bash
python3 scripts/clean_vtt.py vid.en-orig.vtt          # transcript → stdout, word count → stderr
python3 scripts/clean_vtt.py vid.en-orig.vtt > out.txt
```

Paths are relative to this skill's base directory. Pass the largest `vid.en*.vtt`
file. The result is a clean, readable transcript to summarize, digest, or (sparingly) quote.

## Fallbacks

- **No `uvx`?** `pipx run yt-dlp …`, or `pip install -U yt-dlp` then `yt-dlp …`. (`uvx`/`pipx`/`pip` — check with `command -v`.)
- **No English track?** `uvx yt-dlp --list-subs 'URL'` shows available languages; re-run with the right `--sub-lang`, then translate the cleaned text.
- **No captions at all** (rare — some music/short/kids videos): there is no transcript to extract; say so rather than inventing one. Do **not** guess a video's content from its title.
- **Sandboxed Bash with no network?** This step needs network egress; run it where the shell can reach `youtube.com`.

## When digesting into notes

Fetch the real transcript first — never summarize a video from its title or thumbnail. Note the channel/author (from oembed) so any digest can weight source bias, and cite the `youtube.com/watch?v=…` URL.
