---
name: awesomeharness
description: Ro's coding loop: /awesomeharness or any build, refactor, audit.
---
Args=resume point; else STATE_CURRENT.md, no archives. Delegation: CLAUDE.md/AGENTS.md (router/pins). Scoped reads (main: no multi-file `cat`; over 8K chars = rg/ranges or a reader agent), `ml search`, `~/.claude/tools/{l1,skeleton}.py` before bodies. Graphify=structure, Semgrep=AST, `rg`=text. Lazy-load specs/skills/MCPs.

0. `python3 $AH/tools/state-distiller.py . --budget` AH=~/Downloads/awesome-harness. Prune <=5m: detail out, pointers in; propose global changes only.
1. Looks/video/copy: one rough page or beat to Ro first; no spec or audit until picked. Ponytail first. Prove REUSE/ADAPT/REJECT on live files; STOP if covered.
2. Non-trivial: scope to atoms via .planning/units/SCOPE-TEMPLATE.md per $AH/docs/scope-to-atoms.md; no spec for a leaf with an open question.
3. Spec from TEMPLATE.md (same dir): CONTEXT/REUSE/CHANGE/GOAL/VERIFY. GOAL=end state/exclusions; VERIFY=fallible commands+pass criteria. You own FILE PLAN; builders report unplanned files/overruns.
4. TEAMS ALWAYS (Ro 12-27): one cloud TEAM LEAD per project, Claude or Codex by room (`dispatch-cloud.sh <spec>` [--claude], <=10 parallel per chat, gates/audits not counted, own unit/ branch). Paste $AH/docs/team-leads.md into its spec: the lead splits work among its own sub-agents, has it checked, owns it until live. Solo builder only for a small fix; local only sans cloud env; no concurrent siblings in dirty trees. Same turn: dispatch all independent units; check `dispatch-cloud.sh --status` every 15m; STALLED: ping+re-dispatch. QUESTION/BLOCKED climbs one level at a time: sub-agent -> team lead -> main -> Ro; each level answers what it knows (main: ANSWER: in spec, push, re-dispatch --force); Ro: only what main cannot settle, and spend/prod/secrets.
5. `verify-run.sh <spec>` receipt; distinct routed auditor gets `audit-prompt.sh <spec>`:
CRITICAL: loss/security/secrets/money. HIGH: normal path wrong/invented API/unmet GOAL. MEDIUM: edge input/I/O/risky untested branch/test cannot fail/unvetted perf claim. LOW: style.
VERDICT REJECT: CRITICAL/HIGH, MEDIUM in money/auth/secrets/data-loss/prod data, or missing/failing VERIFY. PASS WITH FIXES: other MEDIUM/LOW; PASS: only <=LOW. Fix real items; REJECT needs a real input or file, else it is a note. One audit + one fix check; rejected twice = simplify the spec, never a third patch or ship (money/login/client data/real mail: until clean). Check tree/output; reports are claims.
6. While building: touched tests; full suite once, before merge (CI where it exists), real output. Renders `timeout 600 … </dev/null`; watch deploys in background. Commit scoped; ml record; .now.md (NOW/LAST_VERIFIED/NEXT <=5 lines), STATE resume, push. Handoff /compact-prep, /clear.

Gates: `$AH/docs/{quality-gates,perf-check}.md`; TS pre-handoff: `trellis audit . --json --baseline .artifacts/trellis/baseline.json` (exit 2 rejects).
Reports: .artifacts/agent-reports/<task>.md; return <=8 lines: verdict/change/proof/risk/next/path; no logs/diffs/code.

Never: report 'running' unchecked; source >200 lines (shrink touched; Ro may waive); erase unrelated dirty work by force/reset/clean/stash/restore; unauthorized spend/prod mutation/messages/destruction.
