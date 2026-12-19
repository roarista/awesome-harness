# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
12-19 ~08:25Z flow mgr Intrn. Plan origin/plan/browser-1218 (U1-U12 all merged or in flight). Specs: origin/plan/lanes-1218. Sweep: ~/.claude/tools/flow/flt.sh PLUS scan AUDIT-*/LANDCHECK-* tips for READY (flt misses them).
Merged 12-19 (this chat): #1085 gmail AI-read deny, #1100 deny harden, #1093 U8 li ext, #1084 waterfall, #1096 mail poll allowlist, #1094+#1106 find person, #1105 chat fact card, #1095 U9c attach, #1107 U9b confirm, #1098 pacing (research.run v5). U9 complete.
In flight: #1078 GMAIL-READ-EXT FIX 4 (5 rejects; same address AND same name) -> fix-check audit; FORM-ON-ALL building (file plan widened, FORM_ON default all) -> audit (also check form_not_enabled packets stuck 'building'); #1108 PEOPLE-XRAY-CLOUD landcheck; #1110 HEADLESS-DELETE-LI landcheck + M1 fix; AUDIT-GMAIL-SUBJECT-MASK-1; AUDIT-APPLY-ATTACH-LOWS-1.
Queued: HEADLESS-DELETE apply half (BLOCKED on live callers until FORM-ON-ALL lands); CLOUD-GOOGLE-SEARCH after #1078 (ext-relay.ts); SERPAPI-JOBS-DELETE after #1108 (Ro open item, default delete SerpApi keep ATS).

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
