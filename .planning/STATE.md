# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-28 03:30Z. Codex is back (99% of its week left). Ro: Codex cloud sub-agents, gpt-6.2-sol, low, for everything. No new Claude agents.
- #1733 live on worker and web 03:28Z. Revert ready: 57925197a4.
- Ro's 8 applications CANNOT be prepared again: no such button while an unsent application exists (checked on prod 03:45Z; no standing Apply on 88ede9c0). Needs PREPARE-AGAIN-OPEN (MASTER-LIST 1a), then press them.
- ASK-ONCE-1227 DROPPED 03:52Z after its fifth REJECT (own link signed on employer/reference fields). Replaced by unit/TEAM-ANSWERS: suggest, student presses; plus answers on About me. Never fill by wording again.
- CODEX TEAMS sent 03:13Z, all pushing (specs in ~/.claude/jobs/be10d9dd/tmp/units1228/<UNIT>): DECLINED-NOWHERE (carries TEAM-PEOPLE-EMAIL, 0572+0573), TEAM-SPEED (0571), TEAM-ROLES-JOBS, TEAM-CHAT-SCREENS, LIST-PROOF (result: .planning/list-proof/RESULT-SUMMARY.md on its branch). Each READY: separate Codex audit, one Mac gate at a time, merge, live look.
- 03:50Z: TEAM-ROLES-JOBS audit 1 found 3 HIGH, fix 1 sent. TEAM-CHAT-SCREENS a265b0a01a in audit 1. TEAM-SPEED d6ee2ea286 (main + main .now.md in it) in the Mac gate since 03:53Z; then PR, merge, watchlive (boxes roll), batching stays off.now.md). Send tool: ~/.claude/jobs/be10d9dd/tmp/unit.sh; watcher: watch-codex.sh there.
- 04:36Z BOARD: TEAM-SPEED Mac gate d6ee2ea286 green except 2 outdated tests (networking-backlog-ticks); team fixes the test only, then tk/land-part.sh src/cron src/needs src/schedule src/orchestration, PR, merge. Runner: 4 mutant tests red only on this branch (target-fencing, isolation), sent back 04:37Z.
- In audit (Codex): DECLINED-NOWHERE b7487d5114 audit 1 (test:perf on the Mac GREEN 12 of 12, same time as main), TEAM-ROLES-JOBS SPLIT after 2 REJECTs into ROLES-FILTERS (web only) and JOB-IDENTITY (4 boards only); its redirect and link follow-up parts wait, TEAM-CHAT-SCREENS audit 2, TEAM-APPLICATIONS ddd32363c4 audit 1. TEAM-ANSWERS fix 1 running (migration 0576).
- 04:50Z: LIVE FAULT found by audit: an approved email still goes out after its job is declined when another job there is kept. unit/SEND-GATE-DECLINE sent, lands FIRST. DECLINED-NOWHERE audit 1 REJECT, fix 1 sent (only regressions + 4 named). TEAM-CHAT-SCREENS fix 2 = delete the number rewriter. JOB-IDENTITY answer 1 sent. Ro decided: no count check at send.
- unit/TEAM-APPLICATIONS sent 03:52Z (Prepare again first, then unseen answer, map_failed words, tick lock). THEN: 3b people items after DECLINED-NOWHERE, extension 0.4.10 with TABS-10.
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
