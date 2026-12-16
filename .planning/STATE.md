# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
Flow mgr Intrn, night 12-16 (Codex-only; Codex 0% REACHED, waits for Ro reset in the Codex app). Merged tonight #959-#980: R1 research.run live + RUNNER-0118 + R67 needs-queue + frozen-now (#975) + fenced-box (#980) fixes; planner verified correct (6a12bf51 fully researched). Tailor #966/#970 merged but LIVE FAIL (resume_title_invalid; TAILOR-TITLE-LIVE + TAILOR-FACTS-OVERRIDE specs queued). EMAIL-FIND-HEALTH FIX 3 (=FIX 1 + comment) landcheck stalled on quota. Board: Intrnv3/.planning/RO-TRACKER.md (local only). Ro morning list on board.
Next: on reset, post-reset queue: EMAIL-FIND-HEALTH landcheck -> merge; TAILOR-TITLE-LIVE -> FACTS-OVERRIDE -> SEND-DISCONNECT-RACE -> SEND-ANYWAY-SIMPLE -> AP1L audit -> AP2A/AP1D -> BILLING-STATUS-V2 -> EMAIL-FIND-INDEX landcheck; re-audit #975/#980; CLOCK-BOUNDS unit.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
