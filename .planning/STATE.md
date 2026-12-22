# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-22 01:45Z flow mgr Intrn (hourly cron only; Codex cloud builders; Ro 12-20 stopped 2-min sweeps = ~75% of spend). Lanes: intrn 3 = onboarding O1/O2/O4/O5/O6 (o1-search-first fix, o4-fast-onboarding, O5 after O1); f2 = signup/pay (merged #1181 #1183 #1184 #1187; email-link->Stripe gap, then AP4C); me = CHAT-DUP-REPLY + AP1A + merges. Findings: Intrnv3 origin/plan/ro-test-1221:.planning/RO-TEST-1221.md.
- Running: AUDIT-AP1A-APPLICATION-1, AUDIT-CHAT-DUP-REPLY-1, MAIN-GATE-1222 (post-merge gate of f2's 4 unlandchecked merges). PASS -> LANDCHECK (or merge if gate covered) with --match-head-commit, squash.
- Ro 12-21 decided: old-PR item dropped; squash for all lanes; worker-shard dropped. Ro 12-22 yes to both: 22 euploading test accounts deleted via privacy.delete enqueue (verified 0 left, 5 fly apps gone, allowlist restored). Took over #1161 #1162 #1167: AUDIT-UI-FIX-{GMAIL-MODAL-PDF,CAL-DEVICES,CALLASK-404}-1 dispatched (Codex cloud); PASS -> landcheck/merge.
- Prod DB (intrn-staging-db) has IP allowlist; temp entry removed after use.


## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
