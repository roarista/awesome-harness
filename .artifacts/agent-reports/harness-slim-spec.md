# Unit C: contract and file plan
RECALL: ml search 'instruction budget' returned no records. Graphify query state-distiller confirmed CLI/distill boundaries.
ADAPT: tools/state-distiller.py:68-97 already owns read-only planning, archival apply and fail-safe CLI (130-148); add a budget scan here rather than another CLI.
REJECT: tools/check-all/claudemd_drift.py:222-258 scans fixed doc names for stale path/npm references, exits nonzero on drift (main); unrelated contract and already >200 lines.
REUSE: tools/check-all/check_all.sh:40-55 reads base_command/max_file_lines; tools/skill-drift.sh compares repo to installed copies, not the two source variants.
GATE: BUILD. Gap: instruction-size scan, shorter mirrored skill, working template, proposed global text.

## File plan
- tools/state-distiller.py: CLI/archive + budget mode, 148 -> <=200 lines.
- tools/state-budget-selftest.py: runnable boundary/read-only regression check, new -> <=120 lines.
- skills/awesomeharness/SKILL.md and codex/skills/awesomeharness/SKILL.md: same text except invocation slash/$, <=2200 bytes each and <=200 lines.
- templates/check-all.json: supported config keys, <=10 lines.
- README.md: config clarification only if needed, 182 -> <=190 lines.
- .artifacts/agent-reports/global-claudemd-proposed.md: proposed global rewrite, <=2500 bytes, <=200 lines.
- .artifacts/agent-reports/harness-slim-build.md, harness-slim-audit.md, harness-slim.md: evidence, <=200 lines each.
- .planning/STATE.md: replace resume/current scope, 248 -> <=30 lines; preserve entire original in .planning/STATE-ARCHIVE.md and .planning/STATE-ARCHIVE-2026-10-21.md, split at heading, each <=200 lines. Concatenation must equal original exactly.
- .now.md: preserve Unit B handoff in report, replace current resume <=5 lines.
- .northstar.md: append current Unit C status only, objective unchanged.

## Single unit spec
CONTEXT: user UNIT C request is authoritative. Main checkout, unrelated dirty files/hook work exist; do not touch. Read existing skills, ~/.claude/CLAUDE.md, BUILDER_STANDARD.
REUSE: verdicts above. Stdlib os.walk + Path suffice; no dependency.
CHANGE: add read-only --budget mode to state-distiller listing every matching CLAUDE.md/AGENTS.md/SKILL.md over 2500 bytes, STATE.md over 150 lines, .now.md over 5 lines recursively in repo plus three specified global files. Skip dependency/VCS/generated trees, do not follow directory symlinks; don't skip .claude/.codex. One PRUNE path size > budget → remedy line each, or PRUNE: none, always exit 0. Report read errors honestly without claiming clean. Optional .harness overrides only if <=15 lines. --budget wins over --apply and never writes. Preserve original distiller behavior unless needed, state remedy must mention existing --apply and its threshold limitation if unchanged. Shorten both skills identically except invocation words; preserve every non-hook-enforced rule, quality requirements via explicit pointer if necessary, five fields, verdict/rubric, delegation pointer, non-negotiables. Step 0 prune command using installed tools path (tools are installed by install.sh; inspect path), prune findings first <=5min by moving detail, never delete history, globals/out-of-scope produce proposal only. Template base_command npm run -s typecheck && npm run -s lint, max_file_lines 200. Global proposal <=2500 bytes all rules retained; no ~/.claude edits.
GOAL: requested behavior and source budgets; no hooks/git-hook/fmr/other repo/global edits. No commits, no installation, no staging by builder.
VERIFY: selftest old + new, byte bounds and normalized copy equality; budget on . and Consulting output; temp config positive base command marker and negative exit prove keys read; skill-drift real + isolated mirrors (real drift expected until install), repo check-all real output. Record outputs/limitations. All touched source <=200 lines.

## Preserved pre-existing .now.md (Unit B handoff)
NOW: Unit B Agent|Task gate implemented; staging blocked by sandbox .git write; Claude audit awaits login.
LAST_VERIFIED: 167 selftest checks; 11 mutants rejected; 4 payloads; merge twice idempotent; isolated-HOME check-all READY.
NEXT: Authenticated Claude audit per .artifacts/agent-reports/agent-gate.md, then scoped staging and orchestrator live install.
