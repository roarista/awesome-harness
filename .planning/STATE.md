# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
- 12-26 20:35Z ROLE: this chat runs the Intrn UI work and the merge order. Every item of Ro's three lists, one view: /Users/rodrigoarista/Downloads/Intrnv3/.planning/RO-LIST-STATUS-1226.md (update it when something changes). Unit detail: UI-TRACK-1226.md section 0 there.
- GPT only (Ro 12-26): builders Codex Sol 6.2, audits Astra 6.3 (`ui-audit.sh`), low, cloud, as many in parallel as fit (10). No new Claude subagents. Codex Cloud has no Chromium: browser specs run on this Mac, ONE local suite at a time (load 200 made them fail); ports E2E_PORT and STRIPE_FAKE_PORT.
- "HUD" = the startup hud.ai; Ro's own application "GTM Engineer Intern, Summer 2027" was SENT once and confirmed by HUD's mail 12-26 20:28Z. FREEZE over. Explain names like this to Ro in plain words.
- MERGE ORDER from intrn 2 (each on the newest main; after these LAND-RESUME-5 and PLACE-FOLLOW-3 of intrn 2, then the held group; intrn 2 reads the final diff of UI-A-APPROVALS and FIX-GPA-DEFAULT; HOME-ONCE and READY-OPENS still to be placed), one at a time, each only when the one before is live on web AND worker: #1713 UI-TRAIN-4 (723668fc3, tree dc5885f15, main c5325bcfa in; web 5066, Trellis 52, lint, lines green; browser + security rerun going, log /tmp/t4-e1.log, t4-e2.log, t4-s.log), #1706 and #1711 (intrn 3), FIX-FIRST-CARDS, then the held group. Before a merge write intrn 2 the head, after it tell intrn 2 + 3 the sha. Merge: pattern tk/sk-merge.sh, then tk/watchlive.sh, then look live.
- SENT 20:24 to 20:27Z, check each has a commit after its spec, READY -> read diff: UI-LOOK-6, SMALL-TRUTHS-1226, UI-LOOK-4, refresh of UI-B-RESUME, UI-A-APPROVALS, UI-A-APPLICATION. Then UI-A-CONVERSATION refresh.
- Ro 12-26 (to f2): SerpApi not renewed now, no more free-search tests, focus on the product and Ro's fixes. FIX-OUTAGE-NOT-COUNTED parked.
- EXTENSION 0.4.8 is free for Ro since 20:35Z: try = /Users/rodrigoarista/Downloads/intrn-0.4.8-try, store upload = /Users/rodrigoarista/Downloads/intrn-store-0.4.8 (zip sha checked, 3 texts beside it). Ro uploads. After the store serves it: tell intrn 3 and 4.
- Every fault Ro named is mapped in the table at the end of RO-WALK-1225.md; add new ones there the moment Ro says them, then run ~/.claude/tools/flow/ui-notes.sh (pushes list, roughs, specs to notes/ui-1226 in the private repo). New unit: ~/.claude/tools/flow/ui-go.sh <UNIT> <base-ref> [design files]. Audit of a READY unit: ~/.claude/tools/flow/ui-audit.sh <UNIT> <round> "<focus>".
- MINE, next: skill match on the role page (needs a stored result, own spec, after UI-ROLE-PAGE); company size filter (count size_bucket on prod first); after each merge a look on prod with a picture for Ro.
- Left out, no stored data: skill match, "why it fits" line, company LinkedIn, "page 2 of 3". Never fake them.
- Ro's other 8 applications (Trajectory 90903b9f, Happyrobot f283ef8d + cc0645c2, then formic 022dde47 + d98158c9, then the 3 visible Nvidia cards "Not prepared"): press only "Prepare again", after HUD is sent, the new resume is in, and intrn 2 says unit/RESUME-REWRITE-FREE is live and one real tailored PDF was opened. Tell intrn 3 when each group is pressed. Pareto Labs is closed.
- PROPOSAL waiting for Ro: Intrn drafts "Why us" answers from resume + posting, the student edits or approves. Not sent to a builder.
- When the store serves 0.4.8 (id gocnpdbaneamkcopehbemndlkimjblgb, still 0.4.3 on 12-25 18:24Z): tell intrn 3 and 4, then #1285 (c8420caae, held) FIX 4 = merge main + the 4 lines in 753cc406a's commit body, keep #1331's caught listings line.
- Store rule after 0.4.8 (f2 + intrn 4): NEVER make or upload a 0.4.9 zip. Next is 0.4.10 (Lever #1507 + Greenhouse #1563), only after f2 or intrn 4 writes all three: both PRs live, box roll fail=0 on every box, server runner version check live. Texts from STORE-LISTING.md in #1563.
- Tested on 0.4.8, this Mac: 0 of 120 tabs refused, BLANK-TAB-TEST 3 of 3, 0.4.3->0.4.8 with Chrome open keeps the pairing (.artifacts/agent-reports/ext-live-update-043-test.mjs). NOT tested: store-delivered update on a linked Chrome, Google signed-in follow-up.

## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.

## FLOW BOARD 12-16 09:10Z
- EMAIL-FIND-HEALTH (#949): building, not READY. R9: fix check REJECT (redirect to /team) -> FIX 2 Codex re-dispatched 09:09Z. R1-RUNNER-2: landcheck running (gate 2 green); R1-RUNNER QUESTION superseded. SEND-ANYWAY FIX1 30m silent. CALL-LIVE-WIRE blocked (file plan). Close #950 (dup of #951). i2 ask: email.find partial index migration.
