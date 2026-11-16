#!/usr/bin/env python3
"""Check local path citations in Markdown; no network or symbol lookup."""
import argparse
from pathlib import Path
import re
import sys


def citations(text):
    """Yield (path, optional last cited line, source line), once per occurrence."""
    for source_line, line in enumerate(text.splitlines(), 1):
        # Keep quoted paths (including spaces) whole; don't scan them twice.
        for match in re.finditer(r'`([^`\n]+)`|([^\s`\[\](){}"\' ,;]+)', line):
            quoted, bare = match.groups()
            token = (quoted or bare).strip().rstrip('.,;:!')
            if token.startswith('http') or any(c in token for c in '*?<>'):
                continue
            location = re.search(r':(\d+)(?:-(\d+))?$', token)
            last_line = None
            if location:
                last_line = max(int(n) for n in location.groups() if n is not None)
                token = token[:location.start()]
            token = token.split('#', 1)[0]
            has_extension = bool(Path(token).suffix)
            if token.startswith(('~/', '/')) or (has_extension and '/' in token):
                yield token, last_line, source_line


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('markdown', nargs='+', type=Path)
    parser.add_argument('--root', type=Path, default=Path.cwd())
    args = parser.parse_args()
    root = args.root.expanduser().resolve()
    cited = missing = bad = 0
    for markdown in args.markdown:
        try:
            text = markdown.expanduser().read_text(encoding='utf-8')
        except (OSError, UnicodeError) as exc:
            print(f'verify-cited: {markdown}: {exc}', file=sys.stderr)
            bad += 1
            continue
        for token, last_line, source_line in citations(text):
            cited += 1
            path = Path(token).expanduser()
            if not path.is_absolute():
                path = root / path
            if not path.exists():
                print(f'MISSING {token} ({markdown}:{source_line})')
                missing += 1
            elif last_line is not None:
                try:
                    with path.open('rb') as stream:
                        count = sum(1 for _ in stream)
                    if last_line < 1 or last_line > count:
                        print(f'BADLINE {token}:{last_line} ({markdown}:{source_line})')
                        bad += 1
                except OSError as exc:
                    print(f'BADLINE {token}:{last_line} ({markdown}:{source_line}): {exc}')
                    bad += 1
    print(f'verify-cited: {cited} cited, {missing} missing')
    return int(bool(missing or bad))


if __name__ == '__main__':
    sys.exit(main())
