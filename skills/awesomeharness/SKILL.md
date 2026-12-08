---
name: awesomeharness
description: Ro's coding loop: /awesomeharness or any build, refactor, audit.
---
Args=resume point; else STATE_CURRENT.md, no archives. Delegation: CLAUDE.md/AGENTS.md (router/pins). Scoped reads, `ml search` as needed, `~/.claude/tools/{l1,skeleton}.py` before bodies. Graphify=structure, Semgrep=AST, `rg`=text. Lazy-load specs/skills/MCPs.

0. `python3 $AH/tools/state-distiller.py . --budget` AH=~/Downloads/awesome-harness. Prune <=5m: detail out, pointers in; propose global changes only.
1. Ponytail first. Prove REUSE/ADAPT/REJECT on live files; STOP if covered.
2. Non-trivial: scope to atoms via .planning/units/SCOPE-TEMPLATE.md per $AH/docs/scope-to-atoms.md; no spec for a leaf with an open question.
3. Spec from TEMPLATE.md (same dir) CONTEXT/REUSE/CHANGE/GOAL/VERIFY. GOAL=end state/exclusions; VERIFY=fallible commands+pass criteria. Orchestrator owns FILE PLAN; builders stop+report unplanned files/overruns.
4. One routed cloud builder/unit (`dispatch-cloud.sh <spec>`, <=5 parallel, own unit/ branch); local only sans cloud env; no concurrent siblings in dirty trees. No subagents: build/self-audit. SubagentStart injects core rules. Same turn: dispatch all independent units; arm watcher (Monitor `dispatch-cloud.sh --status`, re-arm 30m); STALLED: ping+re-dispatch.
5. `verify-run.sh <spec>` receipt; distinct routed auditor gets `audit-prompt.sh <spec>`:
CRITICAL: loss/security/secrets/money. HIGH: normal path wrong/invented API/unmet GOAL. MEDIUM: edge input/I/O/risky untested branch/test cannot fail/unvetted perf claim. LOW: style.
VERDICT REJECT: CRITICAL/HIGH, MEDIUM in money/auth/secrets/data-loss/prod data, or missing/failing VERIFY. PASS WITH FIXES: other MEDIUM/LOW; PASS: only <=LOW. Fix every item; re-audit rejects. Check tree/output; reports are claims.
6. Unit+repo check-all, real output. Commit scoped; ml record; .now.md (NOW/LAST_VERIFIED/NEXT <=5 lines), STATE resume, push. Handoff /compact-prep, /clear.

Gates: `$AH/docs/{quality-gates,perf-check}.md`; TS pre-handoff: `trellis audit . --json --baseline .artifacts/trellis/baseline.json` (exit 2 rejects; `trellis guide cleanup`).
Reports: .artifacts/agent-reports/<task>.md; return <=8 lines: verdict/change/proof/risk/next/path; no logs/diffs/code. One final summary.

Never: report 'running' unchecked; source >200 lines (shrink touched; Ro may waive); erase unrelated dirty work by force/reset/clean/stash/restore; unauthorized spend/prod mutation/messages/destruction.
