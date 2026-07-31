#!/usr/bin/env python3
"""Clean a YouTube .vtt caption file into plain prose.

Strips WEBVTT headers, timestamp cue lines, inline <...> timing tags, and the
rolling-caption duplicate lines that auto-generated (ASR) tracks are full of.

Usage:
    python3 clean_vtt.py vid.en-orig.vtt            # transcript -> stdout
    python3 clean_vtt.py vid.en-orig.vtt > out.txt  # word count still on stderr

Prefer the largest vid.en*.vtt file (usually *-orig, the raw ASR track).
"""
import re
import sys


def clean(path):
    lines, prev = [], None
    with open(path, encoding="utf-8") as f:
        for raw in f:
            s = raw.rstrip("\n")
            # skip headers, cue-timing lines, and blanks
            if s.startswith(("WEBVTT", "Kind:", "Language:")) or "-->" in s or not s.strip():
                continue
            s = re.sub(r"<[^>]+>", "", s).strip()   # drop inline timing tags
            if not s or s == prev:                   # drop consecutive dupes
                continue
            prev = s
            lines.append(s)
    out = []
    for l in lines:                                  # collapse rolling repeats
        if not out or out[-1] != l:
            out.append(l)
    return re.sub(r"\s+", " ", " ".join(out))


def main(argv):
    if len(argv) != 2:
        sys.exit("usage: clean_vtt.py <captions.vtt>")
    text = clean(argv[1])
    print(f"[{len(text.split())} words]", file=sys.stderr)
    print(text)


if __name__ == "__main__":
    main(sys.argv)
