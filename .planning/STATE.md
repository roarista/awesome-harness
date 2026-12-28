# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-28 03:03Z. Intrn main c58d885252 live (web and worker 00:47Z). Landed since 12-27 20:47Z: #1730 Word-only resume, #1731 MAIL-CONNECT-WHY + SMALL-FIXES, #1732 ASK-IN-CHAT. No deploy hold.
- Ro 12-27: Claude cloud agents may finish the stopped units, all stop at 60% of Claude's week (56% at 03:02Z). tk/watch-cap.sh pushes unit/STOP-1227 at 59%; delete that branch before any later resend. Codex back 01-02 22:29Z.
- RESUME-FULL-PAGE 33eb412312: audits 1 and 2 closed, fix 3 read and good. Final Mac run started 02:53Z (tk/land-part.sh 33eb412312 src/render src/apply; result: /tmp/tk-land-logs/p-w.log; typecheck, lint, lines, Trellis 52 already green). Known red on main too: render-out-of-tx. Pass: gh pr list --head unit/RESUME-FULL-PAGE (a draft may exist), else create; bash tk/merge-pr.sh <pr> unit/RESUME-FULL-PAGE 33eb412312 "<subject>"; bash tk/watchlive.sh. Then prepare Ro's 8 other applications again, checking first that no standing Apply opens before Ro wants it.
- ASK-ONCE-1227: audit 4 REJECT (visa answer on the wrong question). FIX 4 running (session_01D8DB3fy9SsbxxbtTrcTPv7): plain facts only, cron loads the check, main's Skip rule, card names the saved item. Then audit 5 (template: branch unit/AUDIT-ASK-ONCE-1227-4) and tk/land.sh.
- THEN: UNSEEN-ANSWER (plan-card.ts, one snapshot), then TEAM LEADS (docs/team-leads.md) for TEAM-PEOPLE-EMAIL + DECLINED-NOWHERE, TEAM-SPEED, MASTER-LIST 3b. Details of those stopped units: git show 6a6c676:.planning/STATE.md.
- HOW: tk = ~/.claude/tools/flow/tk. resend.sh <UNIT> "<note>" (fails if its worktree exists: then append to the spec in ~/.claude/jobs/be10d9dd/tmp/units1227/<UNIT>, push, dispatch-cloud.sh --claude --force); watch-cap.sh <UNIT>... in background; land.sh <sha> "<e2e specs>" full gate; land-part.sh <sha> <worker paths> after small changes. Only one gate at a time in /tmp/tk-landing. In zsh write "${u}:path".
- MAC: 13 GB free. Flaky or red on main: person-panel (busy Mac), catalog-fix3 (1 in 3), chat.turn.truth (evenings), render-out-of-tx.
- WAITING FOR RO: almost empty resume stops partway or fills the page (default: stops); keep "major" on the free search; slow payment on the same page or its own (recommend same); Google sign-in for the calendar video; extension 0.4.10 upload after main confirms the file.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
