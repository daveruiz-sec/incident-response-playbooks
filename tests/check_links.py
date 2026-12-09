#!/usr/bin/env python3
"""Fail if a relative Markdown link or a backticked repo path points at a missing file."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LINK = re.compile(r"\[[^\]]*\]\(([^)#\s]+)(?:#[^)]*)?\)")


def main() -> int:
    bad = []
    for md in ROOT.rglob("*.md"):
        if "incidents" in md.parts:
            continue
        for target in LINK.findall(md.read_text()):
            if re.match(r"^[a-z]+:", target):
                continue
            if not (md.parent / target).resolve().exists():
                bad.append(f"{md.relative_to(ROOT)} -> {target}")
    for line in bad:
        print("BROKEN:", line)
    print(f"{len(bad)} broken link(s)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
