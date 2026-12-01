#!/usr/bin/env bash
# claude.ai/code cloud environment setup. Env "Setup script" = clone this repo to
# /tmp/ah and run this file. Runs in the cloned target repo. Always exits 0.
# Writes builder rules to ~/.claude/CLAUDE.md and installs the repo's own deps.
# ponytail: no hooks/skills/semgrep/mulch in cloud (laptop-only); the local
# orchestrator re-verifies. Upgrade path: cloud-safe hook subset after U1.
set -uo pipefail
if [ -z "${AH_BOUNDED:-}" ] && command -v timeout >/dev/null; then AH_BOUNDED=1 timeout -k 10 240 bash "$0" "$@"; exit 0; fi
mkdir -p ~/.claude
cat > ~/.claude/CLAUDE.md <<'EOF'
# Cloud builder rules (awesome-harness)
You are a BUILDER for one unit, working on your own branch.
- Do exactly the unit spec. If the plan must change (API, schema, files, scope), STOP and report PLAN_CHANGE_REQUIRED with the reason. Do not decide yourself.
- Touch only files the spec names. Smallest diff; files <=200 lines; no new deps unless the spec says so.
- Run every VERIFY command in the spec and paste its real output. No output = not tested.
- Commit on your branch and push. Never force-push. Never commit secrets.
EOF
if [ -f pnpm-lock.yaml ]; then corepack enable >/dev/null 2>&1; pnpm install --frozen-lockfile || pnpm install
elif [ -f package-lock.json ]; then npm ci || npm install
elif [ -f package.json ]; then npm install; fi
if [ -f uv.lock ]; then (command -v uv >/dev/null || pip install -q uv) && uv sync
elif [ -f requirements.txt ]; then pip install -q -r requirements.txt; fi
exit 0
