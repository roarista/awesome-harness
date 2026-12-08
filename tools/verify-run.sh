#!/usr/bin/env bash
# verify-run.sh — run a unit spec's VERIFY block and write a receipt. No network, no LLM call.
#
# Usage:
#   tools/verify-run.sh <spec.md>
#   tools/verify-run.sh --precheck <spec.md>
#
# Extracts every line of the ```bash block after the "VERIFY:" heading, runs each
# with `bash -o pipefail -c` from the repo root (300s cap per command when `timeout`
# exists), and writes .artifacts/receipts/<spec-basename>.json.
# Exit: 0 PASS, 1 FAIL, 2 UNVERIFIED (no VERIFY block or zero commands).
# A receipt is the only proof a unit was tested.
# --precheck: run VERIFY on the CURRENT tree before any build; print RED/GREEN per line,
# warn on lines that cannot fail (echo/printf only, trailing `; echo ...` or `|| true`).
# Exit 0 if any line is RED, 5 if all GREEN (spec cannot detect missing work), 2 if none.
# Writes no receipt.
set -euo pipefail

PRECHECK=0
if [[ "${1:-}" == "--precheck" ]]; then
  PRECHECK=1
  shift
fi
if [[ $# -ne 1 || ! -f "$1" ]]; then
  echo "usage: verify-run.sh [--precheck] <spec.md>" >&2
  exit 2
fi

SPEC="$1"
SPEC_ABS="$(cd "$(dirname "$SPEC")" && pwd)/$(basename "$SPEC")"
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
CAP=300
BASE="$(basename "$SPEC")"
BASE="${BASE%.md}"
OUT_DIR="$ROOT/.artifacts/receipts"
RECEIPT="$OUT_DIR/$BASE.json"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# --- extract commands: lines of the first ```bash fence after a "VERIFY:" line ---
CMDS=()
in_verify=0
in_block=0
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ "$in_block" -eq 1 ]]; then
    [[ "$line" =~ ^[[:space:]]*\`\`\` ]] && break
    [[ -z "${line//[[:space:]]/}" ]] && continue
    CMDS+=("$line")
  elif [[ "$in_verify" -eq 1 && "$line" =~ ^[[:space:]]*\`\`\`bash[[:space:]]*$ ]]; then
    in_block=1
  elif [[ "$line" =~ VERIFY: ]]; then
    in_verify=1
  fi
done < "$SPEC_ABS"

# --- run each command from repo root, record exit/secs/tail ---
use_timeout=0
command -v timeout >/dev/null 2>&1 && use_timeout=1
i=0
for cmd in "${CMDS[@]+"${CMDS[@]}"}"; do
  start="$(date +%s)"
  set +e
  if [[ "$use_timeout" -eq 1 ]]; then
    (cd "$ROOT" && timeout "$CAP" bash -o pipefail -c "$cmd") >"$WORK/$i.out" 2>&1
  else
    (cd "$ROOT" && bash -o pipefail -c "$cmd") >"$WORK/$i.out" 2>&1
  fi
  rc=$?
  set -e
  end="$(date +%s)"
  printf '%s' "$cmd" >"$WORK/$i.cmd"
  printf '%s\n%s\n' "$rc" "$((end - start))" >"$WORK/$i.meta"
  [[ "$PRECHECK" -eq 0 ]] && echo "[$rc] $cmd"
  i=$((i + 1))
done

# --- precheck: report RED/GREEN per line, warn on unfailable lines, no receipt ---
if [[ "$PRECHECK" -eq 1 ]]; then
  red=0
  green=0
  for ((k = 0; k < i; k++)); do
    cmd="$(cat "$WORK/$k.cmd")"
    rc="$(head -n1 "$WORK/$k.meta")"
    if [[ "$rc" -eq 0 ]]; then
      echo "GREEN [$rc] $cmd"
      green=$((green + 1))
    else
      echo "RED [$rc] $cmd"
      red=$((red + 1))
    fi
    # strip quoted strings and trailing comments so quoted punctuation can't hide a mask
    c="$(printf '%s' "$cmd" | sed -E 's/"([^"\\]|\\.)*"/Q/g; s/'"'"'[^'"'"']*'"'"'/Q/g; s/(^|[[:space:]])#.*$//')"
    if [[ "$c" =~ ^[[:space:]]*(echo|printf)([[:space:]]|$) && ! "$c" =~ [\|\;\&] ]]; then
      echo "WARN line $((k + 1)): echo/printf-only line cannot fail: $cmd"
    elif [[ "$c" =~ \;[[:space:]]*(echo|printf)([[:space:]][^\;\|\&]*)?$ ]]; then
      echo "WARN line $((k + 1)): trailing echo/printf masks exit status: $cmd"
    elif [[ "$c" =~ \|\|[[:space:]]*(true|:)[[:space:]]*$ ]]; then
      echo "WARN line $((k + 1)): trailing '|| true' masks exit status: $cmd"
    fi
  done
  echo "PRECHECK SUMMARY: $red RED, $green GREEN of $i"
  if [[ "$i" -eq 0 ]]; then
    echo "PRECHECK: no VERIFY commands found" >&2
    exit 2
  fi
  if [[ "$red" -eq 0 ]]; then
    echo "PRECHECK: all VERIFY lines already pass; spec cannot detect missing work"
    exit 5
  fi
  exit 0
fi
mkdir -p "$OUT_DIR"

# --- tree state ---
head="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || echo unknown)"
dirty=false
[[ -n "$(git -C "$ROOT" status --porcelain 2>/dev/null)" ]] && dirty=true

# --- write receipt (python3 stdlib for safe JSON) ---
status="$(python3 - "$WORK" "$i" "$SPEC_ABS" "$ROOT" "$head" "$dirty" "$RECEIPT" <<'PY'
import hashlib, json, os, sys, datetime
work, n, spec, root, head, dirty, receipt = sys.argv[1:8]
n = int(n)
results = []
for k in range(n):
    with open(os.path.join(work, f"{k}.cmd"), encoding="utf-8", errors="replace") as f:
        cmd = f.read()
    with open(os.path.join(work, f"{k}.meta")) as f:
        rc, secs = f.read().split()
    with open(os.path.join(work, f"{k}.out"), encoding="utf-8", errors="replace") as f:
        tail = "".join(f.readlines()[-40:])
    results.append({"cmd": cmd, "exit": int(rc), "secs": int(secs), "tail": tail})
if n == 0:
    status = "UNVERIFIED"
elif all(r["exit"] == 0 for r in results):
    status = "PASS"
else:
    status = "FAIL"
with open(spec, "rb") as f:
    sha = hashlib.sha256(f.read()).hexdigest()
rel = os.path.relpath(spec, root)
doc = {
    "spec": spec if rel.startswith("..") else rel,
    "spec_sha256": sha,
    "tree": {"head": head, "dirty": dirty == "true"},
    "ts": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
    "results": results,
    "status": status,
}
with open(receipt, "w", encoding="utf-8") as f:
    json.dump(doc, f, indent=2)
    f.write("\n")
print(status)
PY
)"

echo "STATUS: $status"
echo "RECEIPT: $RECEIPT"
case "$status" in
  PASS) exit 0 ;;
  FAIL) exit 1 ;;
  *) exit 2 ;;
esac
