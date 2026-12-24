# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-24 05:45Z flow mgr Intrn, one hourly cron (:17). Claude for everything, no Codex. Nothing of mine is building.
- #1340 phone scroll live (fc16b825d), prod swipe check passed at iPhone size. Ro asked to try a real iPhone, no answer yet. If the opening video stutters: WebKit can skip mom-phone.mp4 for the 1.3 MB mom.mp4 (known, unfixed).
- Extension 0.4.7 (form filling #1324/#1345 + Google names #1370): zip built from 2f4253bce, 281 tests pass, in /Users/rodrigoarista/Downloads/intrn-store-0.4.7/ with STORE-TEXTS-0.4.7.md. RO uploads by hand (dashboard blocks automation). Worker and runner image are clear (intrn 4, 12-24 01:55Z). Never upload 0.4.6. Store served 0.4.3 at 05:40Z.
- Store text and apps/extension/STORE-LISTING.md say Intrn "never submits a form for you": false since #1295 (one approved Submit, off Ashby). STORE-TEXTS has the fix; STORE-LISTING.md in Intrnv3 still needs the same edit (not started).
- ASKED Ro, no answer: add "It fills in job applications you approve, and on some sites presses Submit for you." to the consent text (apps/web/components/ext-install.tsx ExtConsent) and /privacy#extension (components/legal/privacy-collect.tsx) before the store review. Yes -> one small unit, live before Ro submits.
- ASKED Ro in intrn 4, no answer: may Intrn press Submit on Ashby. Does not hold 0.4.7.
- When the store serves 0.4.7: message intrn 4 (it checks one approved Ashby fill without Submit), then #1285 (c8420caae, held) FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- If apps/extension or packages/page-scripts or packages/contracts changes on main before Ro uploads: rebuild the zip (detached worktree, full pnpm install, pnpm test, pnpm run package) and tell Ro.
- Queued, no spec: research reads served only by the claiming device's own link (extension-socket.ts:168 linkFor); flaky test people/research-people.test.ts "retries dead orders on a later day" (cause in PERSON-GOOGLE-STOP-audit1.md on unit/AUDIT-PERSON-GOOGLE-STOP-1); Inbox thread paging repeats a message when timestamps have microseconds.
- Onboarding round 1 results: Intrnv3/.artifacts/agent-reports/ST-ROUND-1.md; intrn 4 owns the fixes (WALK-*). Round 2 needs a signed-in Chrome for ST7.
- Before any Intrn merge: `~/.claude/tools/intrn-runner-roll.sh --login-open` prints clear, and message intrn 3 and intrn 4 (web merges restart the worker too).
- Lanes: intrn 4 = WALK-*, intrn 3 = onboarding tests, intrn 2 = meeting helper + calendar, cntrl db = central units. Each chat merges its own.


## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
