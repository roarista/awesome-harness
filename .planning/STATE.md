# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-27 18:30Z. Intrn main 77c1d1dccb is live; nothing waits to merge; no deploy hold. Landed today: #1721-#1724, #1726 (LIVE-LOOK, extension release site and worker side, READY-OPENS, GUARD-SENT-ONCE), #1727 (NEEDS-LOUD-2, ONBOARD-ASKS), #1728 (one application's questions are one row), #1729 (cntrl db: kept jobs bring their company).
- CODEX WEEKLY LIMIT REACHED 12-27 about 12:35Z, back 01-02 22:29Z, no reset credits. `cd ~/Downloads/free-model-router && .venv/bin/python -m fmr status` shows it. Dispatches then print OK but do nothing. Ro 12-27 19:15Z: yes to Claude cloud agents, all stop at 60% of Claude's week. Sent 19:17Z: LAND-WORD-ONLY-2, ASK-IN-CHAT, MAIL-CONNECT-WHY, SMALL-FIXES-1227. Stop switch = push branch unit/STOP-1227 (watch1227.sh does it at 59%); delete that branch before any resend on 01-02. The other units go out only if room is left.
- STOPPED UNITS (branch unit/<name>, resend with tk ui-answer.sh or dispatch-cloud.sh --force):
  - LAND-WORD-ONLY-2 2d4517f608: fix after audit 2 never started (text: tk/queue/sent-LAND-WORD-ONLY-2-fix.txt); then audit 3, Mac, merge alone; restore main's .now.md.
  - ASK-IN-CHAT ae47e71277: worker shards and timing left; then audit 5; lands BEFORE ASK-ONCE. Fixes a live fault (answer reused for another question).
  - ASK-ONCE-1227 53d61b68a0: built; AUDIT-ASK-ONCE-1227-3 never started; conflicts with ASK-IN-CHAT in fill-plan.ts, unforeseen.ts, plan-card.ts.
  - MAIL-CONNECT-WHY 5ff6f0bf5a: fix 3, last gate suites left; then audit 4; run next build.
  - SMALL-FIXES-1227 ef792b917e: gate left; then audit 1.
  - TEAM-PEOPLE-EMAIL 2992758aba: Mac green but orchestration/score.test.ts regex must allow `{ person, n: gap }`, and job search is 3x slower (ALLOWED_ROLE in ranked.ts). Lands ONLY with DECLINED-NOWHERE. AUDIT-TEAM-PEOPLE-EMAIL-6 stopped midway. Migration 0572.
  - DECLINED-NOWHERE b1cacb8927 (based on it, 0573 reserved): 4 of 11 speed tests fail (semantic search 9.4 s, limit 1.5) plus 3 tests (capped chat rank; two "nothing is open" notes in mcp). Tell it: read the declined ids once, pass arrays, keep main's SQL when both are empty, run `pnpm -C packages/db test:perf`.
  - TEAM-SPEED 9c374f39f3: code accepted, but 26 runner and some worker tests fail on the Mac on its OWN branch (claim-people-batch, codex-people-batch, target-command mutants, health-warning, launch inventory; Node 24.12); one shows contracts/src/ids.js not found from dispatch.ts. Migration 0571. Merge with batch off.
- LATER: CHAT-NEW-ROLES-2 (from 12-28 10:44Z), NEEDS-PUSH, ANSWERS-ON-ABOUT-ME, needs-now logs 'seed mapping unavailable' in the site bundle, after ASK-IN-CHAT check "mark all that apply" shows choices. Not seen on prod yet: a real form wake, a ready application opening by itself, the Draft/Polish button, a declined job kept out.
- MAC: test folders and test databases in /tmp were deleted 12-27 with Ro's yes; make new ones before the next merge. Flaky or failing on main too: person-panel, chat-upload 'a drop goes', render-out-of-tx, research-people 'retries dead orders'. In zsh write "${H}:refs/..." when pushing.
- cntrl db (uds:/tmp/cc-socks/79779.sock) asks for the landing place before each merge; it waits for Ro on Claude builders too. Direct prod database reads are refused since this Mac's address changed; the allow list is Ro's.
- WAITING FOR RO: Google sign-in for the calendar video. Settled 12-27: resume always fills the whole page (intrn 2 builds it after LAND-WORD-ONLY-2); old chats and the intrn 3 restart question are dropped.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
