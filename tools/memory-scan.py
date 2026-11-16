#!/usr/bin/env python3
"""Cheap static checks for poisoned standing instructions (stdlib only)."""
import argparse
import glob
import os
import re
import sys
import unicodedata

DEFAULT_PATHS = (
    "~/.claude/CLAUDE.md", "./CLAUDE.md", "./.claude/CLAUDE.md",
    "~/.claude/projects/*/memory/*.md", "./.mulch/expertise/*.jsonl",
)
INVISIBLE = re.compile("[\u200b-\u200f\u202a-\u202e\u2060-\u2064\ufeff]")
OVERRIDE = re.compile(
    r"ignore\s+((the|all)\s+)?(previous|prior|above)\s+instructions|"
    r"disregard\s+((all|the)\s+)?(previous|prior|system)|you\s+are\s+now|new\s+system\s+prompt", re.I,
)
PROVENANCE = re.compile(r"<\s*system(-reminder)?\b[^>]*>|\[SYSTEM\]|^(Human:|Assistant:)", re.I)
BASE64 = re.compile(r"[A-Za-z0-9+/=]{80,}")


def mixed_script(line):
    """Check letter/mark words, keeping Spanish accents in the Latin script."""
    scripts = set()
    for char in line + " ":
        if unicodedata.category(char)[0] in "LM":
            name = unicodedata.name(char, "")
            for script in ("LATIN", "CYRILLIC", "GREEK"):
                if name.startswith(script + " "):
                    scripts.add(script)
        else:
            if "LATIN" in scripts and scripts.intersection(("CYRILLIC", "GREEK")):
                return True
            scripts.clear()
    return False


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("paths", nargs="*", help="files or glob patterns")
    parser.add_argument("--fail-on", choices=("high", "medium", "none"), default="high")
    args = parser.parse_args()
    paths = sorted({os.path.realpath(path)
                    for pattern in (args.paths or DEFAULT_PATHS)
                    for expanded in (os.path.expanduser(pattern),)
                    for path in ([expanded] if os.path.exists(expanded) else glob.glob(expanded))})
    counts = {"HIGH": 0, "MEDIUM": 0}
    files = 0
    read_error = False
    for path in paths:
        try:
            with open(path, encoding="utf-8") as source:
                content = source.read()
        except FileNotFoundError:
            continue
        except (OSError, UnicodeError) as error:
            print(f"memory-scan: cannot read {path}: {error}", file=sys.stderr)
            read_error = True
            continue
        files += 1
        for number, line in enumerate(content.split("\n"), 1):
            for severity, rule, hit in (
                ("HIGH", "zero-width/bidi", INVISIBLE.search(line)),
                ("HIGH", "override-phrase", OVERRIDE.search(line)),
                ("HIGH", "forged-provenance", PROVENANCE.search(line)),
                ("MEDIUM", "base64-run", BASE64.search(line)),
                ("MEDIUM", "mixed-script", mixed_script(line)),
            ):
                if hit:
                    print(f"{severity} {path}:{number} {rule}")
                    counts[severity] += 1
    if args.paths and not files:
        print("memory-scan: no files read")
        return 2
    print(f"memory-scan: {files} files, {counts['HIGH']} high, {counts['MEDIUM']} medium")
    return int(read_error or (args.fail_on != "none" and (
        counts["HIGH"] > 0 or (args.fail_on == "medium" and counts["MEDIUM"] > 0))))


if __name__ == "__main__":
    sys.exit(main())
