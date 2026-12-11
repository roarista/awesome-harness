# awesome-harness — State
Canonical policy: .northstar.md. History: STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md (verbatim).

## Active Resume Point
2026-12-10: the lean plan was checked by 5 auditors, then applied. Deep pruning REJECTED (about 2K tokens saved per chat, taste/money rules lost). Applied: false/stale lines fixed in all 5 projects (originals in each memory/archive-2026-12-10 and ~/.claude/lean-drafts), per-chat handoffs ($CLAUDE_JOB_DIR/lane -> CONTINUE-<lane>.md, .now-<lane>.md), staged-only commit scan, speed rules in skills/awesomeharness + ~/.claude/CLAUDE.md. Bash output cap REJECTED: 49 of 111 capped outputs were reopened.
Next: Intrn PR 607 (CI in 4 lanes, FIX1 dispatched) and PR 605 (AGENTS.md): green CI, then the Intrn chat merges. Deploy-only-when-green comes after 3 green main runs. Ask Ro: make this repo private.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.
