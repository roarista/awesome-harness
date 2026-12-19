# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
12-19 ~03:30Z flow mgr Intrn. Plan origin/plan/browser-1218 (U1-U12). Queued specs + lane prompts: origin/plan/lanes-1218. Sweep tools: ~/.claude/tools/flow/ (flt.sh = report-once sweep, spec.sh = commit spec branch + dispatch, lanes.txt = tracked lanes).
Merged 12-18/19: U1 #1048, U3a #1049, U3b #1057, U3c #1058, U4 #1059, U5 #1060, U6a #1055, U6b #1050, U7 #1047, U2 #1063, billing #1051, gjobs-delete #1062, copy #1074/#1075/#1076, cards #1077/#1082, worker plan #1071 + prompt #1083 + pacing #1090, chat targets #1091, wall #1092, submit click #1088, E2E #1087, gmail allowlist #1066 (no final audit pass, Ro told), mail events #1080.
In flight: LANDCHECK-GMAIL-DENY-AI-READ (urgent prod privacy, merge on green), LANDCHECK-LI-EXT-SWITCH-2 (#1093), LANDCHECK-APPLY-ATTACH-EXT, LANDCHECK-MAIL-POLL-ALLOWLIST, GMAIL-READ-EXT FIX 2 -> narrow audit-3, AUDIT-CHAT-ASK-FACT-CARD-3, AUDIT-WATERFALL-THIN-ROLE-2, AUDIT-FIND-PERSON-NO-NATIVE-2, APPLY-SUBMIT-EXT-CONFIRM, PACING-FOLLOWUP.
Queued: HEADLESS-DELETE (after U8 #1093 + U9 parts), FORM-ON-ALL (after U9 confirm+attach; E2E merged).

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
