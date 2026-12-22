#!/usr/bin/env bash
# route-model.sh — deterministic, hardcoded task->model table. No network, no LLM call.
#
# Usage:
#   tools/route-model.sh "<task description>" [--files N] [--model X]
#   ROUTE_MODEL=<model> tools/route-model.sh "<task description>"
#
# Prints a NECESSITY verdict first (LAUNCH / DO-NOT-LAUNCH), then, if LAUNCH,
# AGENT / MODEL / EFFORT / WHY. Edit the table below by hand — that is the point.
set -euo pipefail

TASK=""
FILES=0
OVERRIDE_MODEL="${ROUTE_MODEL:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --files) FILES="$2"; shift 2 ;;
    --model) OVERRIDE_MODEL="$2"; shift 2 ;;
    *) TASK="$1"; shift ;;
  esac
done

if [[ -z "$TASK" ]]; then
  echo "usage: route-model.sh \"<task description>\" [--files N] [--model X]" >&2
  exit 2
fi

FMR_HOME="${FMR_HOME:-/Users/rodrigoarista/Downloads/free-model-router}"
FMR_PYTHON="$FMR_HOME/.venv/bin/python"
export FMR_CWD="${FMR_CWD:-$PWD}"  # fmr runs after cd "$FMR_HOME"; .harness pins are read from the caller repo
lower="$(echo "$TASK" | tr '[:upper:]' '[:lower:]')"
is_judgment=0
echo "$lower" | grep -qE '\b(audit|review|verify|red.?team|second opinion|architect the|decide (between|whether)|forensic|analys[a-z]*|investigat[a-z]*|inspect|read.?only|do not edit|don.t edit|no edits|survey|census|mine the transcripts)\b' && is_judgment=1
launched=0  # build LAUNCH (not judgment) -> append DISPATCH line on exit
dispatch() {
  [[ "$launched" -eq 1 && "$is_judgment" -eq 0 ]] || return 0
  if [[ "$(git -C "$FMR_CWD" remote get-url origin 2>/dev/null || true)" == *github.com* ]]; then
    echo "DISPATCH: cloud -> ~/.claude/tools/dispatch-cloud.sh <spec>   (local builder only with LOCAL-BUILD: <reason>)"
  else echo "DISPATCH: local (no GitHub origin)"; fi
}
trap dispatch EXIT
if [[ -z "${FMR_DISABLE+x}" && -x "$FMR_PYTHON" ]]; then
  # No temp files: inside a Codex seatbelt sandbox $TMPDIR is not writable.
  fmr_args=("$FMR_PYTHON" -m fmr route)
  [[ -n "$OVERRIDE_MODEL" ]] && fmr_args+=(--model "$OVERRIDE_MODEL")
  fmr_args+=(-- "$TASK")
  if fmr_output="$(cd "$FMR_HOME" && perl -e '$SIG{TERM}="IGNORE"; my $timeout=shift @ARGV; my $p=fork; if(!$p){setpgrp; $SIG{TERM}="DEFAULT"; exec @ARGV} $SIG{ALRM}=sub{kill "TERM",-$p; sleep 2; kill "KILL",-$p; exit 124}; alarm $timeout; waitpid $p,0; exit($?>>8)' 20 "${fmr_args[@]}")"; then
    first_line="${fmr_output%%$'\n'*}"
    if [[ "$first_line" == NECESSITY:\ DO-NOT-LAUNCH:* ]]; then
      echo "$first_line"
      printf '%s\n' "$fmr_output" | grep '^ID: ' || true
      exit 0
    fi
    builder_line="$(printf '%s\n' "$fmr_output" | grep '^BUILDER: ' || true)"
    if [[ "$first_line" == "NECESSITY: LAUNCH" && "$builder_line" =~ ^BUILDER:\ ([^[:space:]]+)\ via\ ([^[:space:]]+)\ effort=([^[:space:]]+) ]]; then
      printf '%s\n' "$fmr_output"; launched=1
      echo "AGENT: ${BASH_REMATCH[2]}"
      echo "MODEL: ${BASH_REMATCH[1]}"
      echo "EFFORT: ${BASH_REMATCH[3]}"
      echo "WHY: fmr route (see above)"
      exit 0
    fi
    echo "ROUTER: fmr unavailable (malformed output), using legacy table" >&2
  else
    fmr_status=$?
    if [[ "$fmr_status" -eq 124 ]]; then
      fmr_reason="timeout"
    elif [[ "$fmr_status" -eq 3 ]]; then
      echo "NECESSITY: DO-NOT-LAUNCH: no Claude model has room right now; tell Ro (Codex only if Ro asks: --model gpt-6.2-sol)"
      exit 0
    else
      fmr_reason="exit $fmr_status"
    fi
    echo "ROUTER: fmr unavailable ($fmr_reason), using legacy table" >&2
  fi
fi

# ---------------------------------------------------------------------------
# STEP 1: NECESSITY CHECK — fires before any model is picked. 51.9% of all
# tokens go to the subagent fleet; the fix is fewer launches, not cheaper ones.
# ---------------------------------------------------------------------------
if [[ -z "$OVERRIDE_MODEL" ]]; then
  if [[ "$FILES" -le 1 ]] && echo "$lower" | grep -qE '^(read|cat|show|print|what does|what is in|look at) '; then
    echo "NECESSITY: DO-NOT-LAUNCH: single-file read main can do from context directly"
    exit 0
  fi
  if echo "$lower" | grep -qE '\b(one.?line|single.?line|typo|rename this variable|bump (the )?version)\b' && [[ "$is_judgment" -eq 0 ]]; then
    echo "NECESSITY: DO-NOT-LAUNCH: trivial one-line edit main can make directly, no subagent needed"
    exit 0
  fi
fi

echo "NECESSITY: LAUNCH"; launched=1

# ---------------------------------------------------------------------------
# STEP 2: OVERRIDE — Ro's explicit "run this one with model X". Wins over
# EVERYTHING below, no exceptions, including audit/judgment tasks. Ro's
# directive 2026-08-02: "si Ro nombra un modelo, se usa ese" — the previous
# auditor hard-lock that beat the override is gone. Ro always wins.
# ---------------------------------------------------------------------------
if [[ -n "$OVERRIDE_MODEL" ]]; then
  echo "OVERRIDE"
  echo "AGENT: general-purpose"
  echo "MODEL: $OVERRIDE_MODEL"
  echo "EFFORT: medium"
  echo "WHY: explicit override (ROUTE_MODEL/--model) requested by Ro — wins over every rule below"
  exit 0
fi

# ---------------------------------------------------------------------------
# STEP 3: FALLBACK when fmr is broken or times out. Claude only (Ro 12-22);
# builder and auditor stay on different models. No usage data here.
# ---------------------------------------------------------------------------
if [[ "$is_judgment" -eq 1 ]]; then
  printf '%s\n' "AGENT: opus" "MODEL: claude-sonnet-5-5" "EFFORT: high" "WHY: fallback: audit/judgment task"
else
  printf '%s\n' "AGENT: claude" "MODEL: claude-opus-5-5" "EFFORT: medium" "WHY: fallback: build/other task"
fi
