#!/usr/bin/env bash
# test_verify_run.sh — covers PASS / FAIL / UNVERIFIED for tools/verify-run.sh using temp spec files.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$ROOT/tools/verify-run.sh"
TMP="$(mktemp -d)"
TAG="vrtest-$$"
RECEIPTS="$ROOT/.artifacts/receipts"
cleanup() { rm -rf "$TMP"; rm -f "$RECEIPTS/$TAG"-*.json; }
trap cleanup EXIT

fails=0
fence='```'

check() { # name expected_exit expected_status spec
  local name="$1" want_rc="$2" want_status="$3" spec="$4" rc receipt got
  bash "$TOOL" "$spec" >"$TMP/$name.log" 2>&1
  rc=$?
  receipt="$RECEIPTS/$(basename "$spec" .md).json"
  if [[ ! -f "$receipt" ]]; then
    echo "FAIL $name: no receipt at $receipt"; cat "$TMP/$name.log"; fails=$((fails + 1)); return
  fi
  got="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["status"])' "$receipt")"
  if [[ "$rc" -eq "$want_rc" && "$got" == "$want_status" ]]; then
    echo "ok   $name: exit=$rc status=$got"
  else
    echo "FAIL $name: exit=$rc (want $want_rc) status=$got (want $want_status)"
    cat "$TMP/$name.log"; fails=$((fails + 1))
  fi
}

# PASS: every command exits 0
cat >"$TMP/$TAG-pass.md" <<EOF
# spec
VERIFY:
${fence}bash
true
echo hello | grep -q hello
${fence}
EOF
check pass 0 PASS "$TMP/$TAG-pass.md"

# receipt shape check on the PASS receipt
python3 - "$RECEIPTS/$TAG-pass.json" <<'PY' && echo "ok   receipt-shape" || { echo "FAIL receipt-shape"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1]))
assert set(d) >= {"spec", "spec_sha256", "tree", "ts", "results", "status"}, d.keys()
assert len(d["spec_sha256"]) == 64
assert "head" in d["tree"] and isinstance(d["tree"]["dirty"], bool)
assert len(d["results"]) == 2
for r in d["results"]:
    assert set(r) == {"cmd", "exit", "secs", "tail"}, r
PY
[[ $? -eq 0 ]] || fails=$((fails + 1))

# FAIL: one command fails (pipefail makes the pipeline fail too)
cat >"$TMP/$TAG-fail.md" <<EOF
VERIFY:
${fence}bash
true
false | cat
${fence}
EOF
check fail 1 FAIL "$TMP/$TAG-fail.md"

# UNVERIFIED: no VERIFY block
cat >"$TMP/$TAG-none.md" <<EOF
# spec with no verify section
${fence}bash
true
${fence}
EOF
check unverified-noblock 2 UNVERIFIED "$TMP/$TAG-none.md"

# UNVERIFIED: VERIFY block with zero commands
cat >"$TMP/$TAG-empty.md" <<EOF
VERIFY:
${fence}bash

${fence}
EOF
check unverified-empty 2 UNVERIFIED "$TMP/$TAG-empty.md"

if [[ "$fails" -eq 0 ]]; then
  echo "ALL PASS"
  exit 0
fi
echo "$fails test(s) failed"
exit 1
