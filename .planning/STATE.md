# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-27 05:32Z ROLE: this chat runs the Intrn UI work and the merge order. Every item of Ro's lists: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-LIST-STATUS-1226.md (update on change).
- MAIN a41496d00. Merged since 12-26 23:19Z: #1711 saved twice, #1650 unread form card, #1717 resumes, #1718, #1720, #1719 take-back (all live), #1642 HOME-ONCE (deploying 05:30Z; intrn 4 writes when live). No deploy hold: Ro lifted it 12-26 22:31Z.
- NOW: unit/UI-TRAIN-5 = our eleven UI units (Approvals, Application, Conversation, Profile, Resume, first cards, GPA, small truths, UI-LOOK-4, UI-LOOK-6, chat job list + workplace) in ONE branch; it lands as one PR. Builder restarted at 41dd05a4a, last STATUS ffe6b32f4 05:26Z. The round repairs audit 1 (REJECT: "Ready to send" for a failed packet, "is sent as it is" for a changed file, weak skipped-draft test, state said twice) and the browser run (chat title limit, old heading in meeting-prep, role-text, approvals double click, fits cue, roles-page first click, E5 = Send refused 3 s after a move).
- AT READY: 1) read the diff since a6f8e3792, one cause per item of E. 2) join unit/UI-TRAIN-5-B c5ad3da42 (cleared, tests only, merges clean) and main; one conflict: packages/db/test/fact-retrieval-allowlist.test.ts (keep both). 3) chat fixtures need `home: null` in the cards object (HOME-ONCE); new setup card "Where do you live?" after "Where in the US?" may change setup specs. 4) fix check: flow/ui-audit.sh UI-TRAIN-5 2 "<focus>" (full path). 5) full run on the Mac, free now, about 30 min: EXTRA='inbox|today|profile|resume|people|first-day|results|nav-badges|ui-look|running|roles-page|role-text|search|shell|not-found|company-page' PARTS=5 caffeinate -i bash ~/.claude/tools/flow/tk/t5-browser-security.sh <sha> | tee ~/.claude/tools/flow/tk/train5-run.log (last run: 157 passed, 9 failed; part 4 hit the 15 min limit). 6) Trellis: ours may add about 0.09 (red from 52.5; `trellis audit . --json` in /tmp/tk-landing). 7) PR, merge, watchlive, look on prod signed in, sha to intrn 2, 3, 4 and f2.
- KNOWN RED ON MAIN, not ours: chat.turn.truth "asked for by chat" (evenings), render-out-of-tx (R2 put); flaky under load: ashby-send-walk, db testing.test.ts, started-applies 1,000 rows, crm-companies order.
- AFTER US: CHAT-NEW-ROLES-2 4b1529f28 (cleared, own PR, one day after UI-TRAIN-5 is live, because open old tabs reject its field); READY-OPENS #1652 and GUARD-SENT-ONCE (intrn 3, the second conflicts with us in role-card.tsx, they resolve it); FORM-WAKE-LITE (intrn 4); Word-only PDF (f2). PLACE-FOLLOW-3 and -4: rejected, never merge. First fully green merges first, one at a time; one local suite at a time, say so to the other chats.
- LIVE FAULT our train repairs: a tab opened before Skip can still copy a skipped SMS/WhatsApp/phone draft (export.ts has no skip check on main).
- NEVER push a spec to a branch while its builder runs (it stops and parks its work on <branch>-old-<sha8>): use a sibling unit. If GitHub calls hang after the laptop slept, look for an old git ls-remote.
- SPEC TO WRITE: a 150-character draft name is cut on the first results page (first-results-view.tsx:40,47).
- NOT SEEN ON PROD YET: signed-in screens of #1713; "Declined" label of #1711; the paid step of #1706 (asked Ro: straight from payment to the AI sign-in? intrn 3 waits for the answer).
- DISK: 11 GB free of 460. Asked Ro twice to let us list ~/.claude/jobs (63 GB); never delete without Ro's yes to a list.
- MERGE HOW: head to intrn 2, tk/merge-pr.sh <pr> <branch> <tested-head> "<subject>", tk/watchlive.sh in background, look on prod (tk/zz-live.mjs <outdir>), sha to intrn 2 + 3. Scripts in ~/.claude/tools/flow. Full browser + security run: tk/t5-browser-security.sh <branch> (20 min, one local suite at a time); one spec: tk/one-spec.sh <ref> <spec>.
- SPECS TO WRITE: (a) old live hint opens in the next call when a call was left without Stop (cursor owned per call id; first try dropped, audit SMALL-TRUTHS-1); (b) day above an older chat's first message, after FIX-FIRST-CARDS; (c) skill match on the role page (needs a stored result); (d) company size filter (count size_bucket on prod first).
- Answer a builder: flow/ui-answer.sh <UNIT> "<commit words>" < text (appends to the spec, pushes, re-sends). Wait: cloud-wait.sh -C ~/Downloads/Intrnv3 unit/<U>. New unit: flow/ui-go.sh.
- GPT only (Ro 12-26): builders Codex Sol 6.2, audits Astra 6.3, low, cloud, up to 10. No new Claude subagents. Cloud has no Chromium.
- "HUD" = the startup hud.ai; Ro's application SENT once and confirmed 12-26. Explain names to Ro in plain words. Ro 12-26: "the UI changes are good".
- Ro 12-26: SerpApi not renewed, no free-search tests, product first. FIX-OUTAGE-NOT-COUNTED parked (audit 2 PASS WITH FIXES: return time in the browser's zone).
- Every fault Ro names goes to the table at the end of RO-WALK-1225.md at once, then flow/ui-notes.sh.
- Left out, no stored data: skill match, "why it fits" line, company LinkedIn, "page 2 of 3". Never fake them.
- Ro's other 8 applications (Trajectory 90903b9f, Happyrobot f283ef8d + cc0645c2, then formic 022dde47 + d98158c9, then the 3 visible Nvidia cards "Not prepared"): press only "Prepare again", after the new resume is in and intrn 2 says unit/RESUME-REWRITE-FREE is live and one real tailored PDF was opened. Tell intrn 3 when each group is pressed. Pareto Labs is closed.
- PROPOSAL waiting for Ro: Intrn drafts "Why us" answers from resume + posting, the student edits or approves.
- 0.4.8 is in the store, so #1285 (c8420caae, held) can get FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- Store rule (f2 + intrn 4): NEVER make or upload a 0.4.9 zip. Next is 0.4.10 (Lever #1507 + Greenhouse #1563), only after f2 or intrn 4 writes all three: both PRs live, box roll fail=0 on every box, server runner version check live. Texts from STORE-LISTING.md in #1563.
- F5/F16 windows on top: Ro tests on 0.4.8. Still there: write a unit; gone: close.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
