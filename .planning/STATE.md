# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-26 (night) Ro: THIS chat orchestrates the Intrn UI work all night, everything through sub-agents and cloud builders, clean context, until coded, pushed, merged; other sessions' code must not be lost. Claude for everything. One hourly cron (:17; re-create if gone).
- List with owners and Ro's words: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-WALK-1225.md (F1-F16). All five roughs in .planning/roughs-1225/index.html approved 12-26; new screens follow that style.
- MINE, building since 06:08Z (sessions in the dispatch log): unit/UI-CHAT-ROLES, unit/UI-YOUR-DAY (part A), unit/UI-ROLE-PAGE, unit/UI-RUNNING. Specs are on the branches. The last two start at unit/STARTED-SHOWN and merge after it; UI-CHAT-ROLES merges after it too. Per READY: one auditor on another Claude model, one fix round, squash merge, look on prod.
- Inventory DONE 06:20Z (Intrnv3/.planning/UI-INVENTORY-1226.md). Out now: a spec agent (units/UI-GAP-*.md: list tabs, Roles filters, Your day leftovers, chat home) and two rough agents (.planning/roughs-1226a and roughs-1226b/index.html). unit/APPROVE-LAYOUT was never merged (Ro's pick A, 12-14); the approvals rough settles it.
- MINE, next: inventory -> units for approved screens not in code, check lost UI branches by content; roughs for screens without a design; Your day for a nearly empty account, rough B1 (recommended) and B2, text in units/UI-YOUR-DAY.md part B, Ro picks; skill match on the role page (Ro told, no objection yet): needs a stored result, so own spec.
- Left out, no stored data: skill match, "why it fits" line, company LinkedIn, "page 2 of 3". Never fake them.
- OTHERS: intrn 3 = STARTED-SHOWN (F1-F3, rough 2), READY-OPENS, LATE-START, PAGES-LAST, PAID-FAST then F6, F14. intrn 4 = UNREAD-CARD-WORDS (F4, after 0.4.8 is in the store), HOME-ONCE (F7+F8). Keep off their files: applications/page.tsx, application-card.tsx, apply-panel.tsx, started-applies.ts, crm-people.ts, apply-state.ts, crm-page.ts, contracts applications.ts, chat/page.tsx, funnel/paid; todo-words.ts, question-cards-field.ts + its card, about-me.ts, settings/about-me/page.tsx.
- HUD step 5 belongs to intrn 2 ("taken"; nothing uploaded or sent by me; I touch nothing). It starts when Ro is away or says go, checks the account first, approves after intrn 4's OK. NO MERGE by anyone until intrn 2 writes SENT. Ro's yes to me 12-25 covers sending the prepared applications.
- F16: research windows on top of Ro come from extension 0.4.3; Ro retests with /Users/rodrigoarista/Downloads/intrn-0.4.8-try. Still there on 0.4.8 = build a fix; gone = close with F5.
- EXTENSION 0.4.8 waits for ONE thing: the first real approved Ashby application (41f1942b). 13 cards open, nothing uploaded, entered or sent. Packet good until 12-31 07:00Z.
- Ro's other 8 applications (Trajectory 90903b9f, Happyrobot f283ef8d + cc0645c2, then formic 022dde47 + d98158c9, then the 3 visible Nvidia cards "Not prepared"): press only "Prepare again", after HUD is sent, the new resume is in, and intrn 2 says unit/RESUME-REWRITE-FREE is live and one real tailored PDF was opened. Tell intrn 3 when each group is pressed. Pareto Labs is closed.
- After HUD went through (intrn 4 says so): (1) last "done" line in ~/.intrn-roll/roll.log says fail=0 and no box or FLY_IMAGE is older than main 8fe3331d8; (2) rename /Users/rodrigoarista/Downloads/intrn-store-0.4.8-NOT-YET to intrn-store-0.4.8; (3) tell Ro to upload the zip (main f36eb1d51, sha256 6376146b...) and paste the 3 texts in STORE-TEXTS-0.4.8.md. Rebuild only if a check finds a fault, and tell intrn 4 first.
- PROPOSAL waiting for Ro: Intrn drafts "Why us" answers from resume + posting, the student edits or approves. Not sent to a builder.
- Ro's walk list: rechecked on prod 12-25; fixes merged by intrn 2/3/4 the same day (#1584 #1589 #1590 #1601 to #1629). NOT looked at on prod by me since: role card descriptions, HUD as one card.
- When the store serves 0.4.8 (id gocnpdbaneamkcopehbemndlkimjblgb, still 0.4.3 on 12-25 18:24Z): tell intrn 3 and 4, then #1285 (c8420caae, held) FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- Store rule after 0.4.8 (f2 + intrn 4): NEVER make or upload a 0.4.9 zip. Next is 0.4.10 (Lever #1507 + Greenhouse #1563), only after f2 or intrn 4 writes all three: both PRs live, box roll fail=0 on every box, server runner version check live. Texts from STORE-LISTING.md in #1563.
- Tested on 0.4.8, this Mac: 0 of 120 tabs refused, BLANK-TAB-TEST 3 of 3, 0.4.3->0.4.8 with Chrome open keeps the pairing (.artifacts/agent-reports/ext-live-update-043-test.mjs). NOT tested: store-delivered update on a linked Chrome, Google signed-in follow-up.
- Never hand Ro 0.4.7 (skipped, Ro 12-24) or 0.4.6; old zips are in ~/Downloads/intrn-store-OLD-do-not-upload/.
- RESUME-CONTACT-SAFE (#1491, wrong contact details from resumes) is on main; prod run not checked by me.
- 12-24 TOP PRIORITY for Intrn: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-WALK-1224.md (owner intrn 3, units WALK4-*).
- Ro still to do: phone check of intrn.dev (if the opening video stutters: WebKit can skip mom-phone.mp4 for the 1.3 MB mom.mp4, known, unfixed); publisher identity verified? (install warning goes away in "a few months", no way to apply).
- Queued, no spec: research reads served only by the claiming device's own link (extension-socket.ts:168 linkFor); flaky test people/research-people.test.ts "retries dead orders on a later day" (cause in PERSON-GOOGLE-STOP-audit1.md on unit/AUDIT-PERSON-GOOGLE-STOP-1); Inbox thread paging repeats a message when timestamps have microseconds.
- Onboarding round 1 results: Intrnv3/.artifacts/agent-reports/ST-ROUND-1.md; intrn 4 owns the fixes (WALK-*). Round 2 needs a signed-in Chrome for ST7.
- Before any Intrn merge: `~/.claude/tools/intrn-runner-roll.sh --login-open` prints clear, and message intrn 3 and intrn 4 (web merges restart the worker too).
- Lanes: intrn 4 = WALK-* + extension, intrn 3 = Ro's walk + onboarding tests, f2 = Lever/Greenhouse Submit, intrn 2 = meeting helper + calendar, cntrl db = central units. Each chat merges its own.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
