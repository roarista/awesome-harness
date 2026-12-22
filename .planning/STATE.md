# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-22 20:05Z flow mgr Intrn, hourly cron only. Ro 12-22: Claude agents for everything (`dispatch-cloud.sh <spec> --claude`). Claude weekly 87%, resets in ~2d22h; Ro 12-22: stay on Claude, do not move to Codex.
- RO-TEST-1221: every fix merged, last one O5 in #1267 (18:14Z). Not checked live on intrn.dev.
- Mine: #1280 POSTING-RELAY-CHECKS b9b26585d -> unit/AUDIT-POSTING-RELAY-CHECKS-2 running. #1285 POSTING-RESEARCH-EVIDENCE d4b1da806 REJECTED twice (old extensions burn the cap, conflict) -> FIX 2 with cut scope dispatched 20:05Z; needs a fresh audit, lands after #1280. Its extension floor needs a store release before posting research runs for students.
- After #1280 lands: spec PERSON-RESEARCH-CHECKS = finding 2 of AUDIT-POSTING-RELAY-CHECKS-1 (LinkedIn consent revoked mid-read still sends the script; on main).
- AP1A-APPLICATION: ANSWER 3 on its branch (timing proof), two dispatches never started. Inbox thread paging repeats a message when timestamps have microseconds (on main, no unit yet).
- Other lanes: intrn 4 = WALK-*, intrn 3 = onboarding, cntrl db = central units. 22 test accounts deleted 12-22.
- Prod DB (intrn-staging-db) has IP allowlist; temp entry removed after use.


## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
