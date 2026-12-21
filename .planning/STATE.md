# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-21 02:40Z flow mgr Intrn: main b8ca41b1c. This chat merged #1147 (AP1R) #1146 (MAIN-REDS-2, leak-suite red fixed); owners merged #1124 #1142 #1145. Post-merge audits PASS: #1142 (audit2), #1143.
- Waiting: LANDCHECK-TRELLIS-54-52 on #1148 head 28200663 (trellis 52.29 PASS; check_all running) -> squash --match-head-commit 28200663 if GREEN/RED-zero-new. AUDIT-AP1Q-JOB-ROUTES-1 on #1149 (money/consent; google_search consent rule superseded by POSTING-NO-CONSENT per Ro 12-20, not a REJECT reason). After AP1Q merges: dispatch AP1A-APPLICATION (deps AP2B-CLICK+AP1Q).
- TAB-GROUP-CLEANUP (other chat, Codex) BLOCKED: needs background.test.ts + ext-fill.e2e.test.mjs (manifest 0.4.1 pin) outside FILE PLAN -> answer: allow those two fixtures. #1144 = audit report only, hold (no notes-only main).
- Ro: old PRs #843-#965 all closed/merged (drop?); squash-for-all rule; worker-shard unit undefined.
## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
