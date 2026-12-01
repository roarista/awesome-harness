#!/usr/bin/env bash
# audit-prompt.sh — print a machine-built audit packet for a unit spec. No network, no LLM call.
#
# Usage:
#   tools/audit-prompt.sh <spec.md> [base-ref]
#
# Prints: spec path + sha256; CHECKLIST (one numbered line per CHANGE/GOAL/VERIFY sentence,
# split on '. ' and ';'); the verify-run.sh receipt or "RECEIPT: MISSING";
# `git diff --stat <base>...HEAD` and the full diff; OUT-OF-PLAN FILES (changed paths
# not mentioned anywhere in the spec text). Default base-ref = merge-base with origin/main.
set -euo pipefail
if [[ $# -lt 1 || $# -gt 2 || ! -f "$1" ]]; then
  echo "usage: audit-prompt.sh <spec.md> [base-ref]" >&2
  exit 2
fi

SPEC="$1"
ROOT="$(git rev-parse --show-toplevel)"
if [[ $# -eq 2 ]]; then
  BASE="$2"
else
  BASE="$(git merge-base origin/main HEAD)" || { echo "audit-prompt: no merge-base with origin/main; pass base-ref" >&2; exit 2; }
fi
NAME="$(basename "$SPEC" .md)"
RECEIPT="$ROOT/.artifacts/receipts/$NAME.json"

echo "AUDIT PACKET"
echo "SPEC: $SPEC"
echo "SPEC_SHA256: $(sha256sum "$SPEC" 2>/dev/null | cut -d' ' -f1 || shasum -a 256 "$SPEC" | cut -d' ' -f1)"
echo "BASE: $BASE"
echo
echo "CHECKLIST (answer each: MET / UNMET / UNCLEAR, with file:line evidence)"
python3 - "$SPEC" <<'PY'
import re, sys
items, key, in_verify, in_block = [], None, False, False
for line in open(sys.argv[1], encoding="utf-8"):
    s = line.rstrip("\n")
    if in_block:
        if s.strip().startswith("```"):
            in_block = False
        elif s.strip():
            items.append(("VERIFY", s.strip()))
        continue
    m = re.match(r"^([A-Z][A-Z-]*):\s*(.*)$", s)
    if m:
        key = m.group(1)
        in_verify = key == "VERIFY"
        s = m.group(2)
    if in_verify and s.strip().startswith("```"):
        in_block = True
        continue
    if key in ("CHANGE", "GOAL") and s.strip():
        for part in re.split(r"\. |;", s):
            if part.strip(" ."):
                items.append((key, part.strip()))
for n, (k, t) in enumerate(items, 1):
    print(f"{n}. [{k}] {t} -> MET/UNMET/UNCLEAR @ file:line")
PY
echo
if [[ -f "$RECEIPT" ]]; then
  echo "RECEIPT: $RECEIPT"
  cat "$RECEIPT"
else
  echo "RECEIPT: MISSING"
fi
echo
echo "DIFF STAT ($BASE...HEAD)"
git diff --stat "$BASE...HEAD"
echo
echo "OUT-OF-PLAN FILES:"
oop=0
while IFS= read -r path; do
  [[ -z "$path" ]] && continue
  case "$path" in .artifacts/*|.mulch/*|.now.md|.planning/STATE.md) continue ;; esac
  if ! grep -qF -- "$path" "$SPEC"; then echo "  $path"; oop=1; fi
done < <(git diff --name-only "$BASE...HEAD")
[[ "$oop" -eq 0 ]] && echo "  (none)"
echo
echo "FULL DIFF ($BASE...HEAD)"
git diff "$BASE...HEAD"
