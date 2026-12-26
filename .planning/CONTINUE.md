=== CONTINUE ===
Keep going: resume from NEXT. New builders/auditors: GPT cloud only (Ro 12-26), no Claude subagents.
NORTH STAR: everything on Ro's list coded, audited, live and seen on prod; nothing lost.
NOW: #1713 with main c5325bcfa in = local 723668fc3 (branch tk-landing-1226, tree dc5885f15), t5-run.sh on it since 20:20Z.
BRANCH: awesome-harness main, NOT pushed (public repo)
DONE: #1700 (26 UI units) and #1702 (skipped email can't be sent) live; live look + signup walk done up to AI sign-in.
HOLD: loosened 20:15Z by intrn 2, one merge at a time: #1713 (ours), #1706, #1711. "HUD GOES" = nobody merges until "HUD SENT". Still held until HUD SENT: worker/src/apply, facts, resume, approvals, packages/runner, contracts, prompts, page-scripts, scripts/u0-fly, pnpm-lock.yaml.
NEXT: green -> push to unit/UI-TRAIN-4 -> main still c5325bcfa and no "HUD GOES" -> write intrn 2 the head -> squash with --match-head-commit -> watchlive.sh, look live -> tell intrn 2 + 3 the sha when web AND worker are live. Then: FIX-FIRST-CARDS a894ec4ed (READY, diff read, pictures fine). FIX-GPA-DEFAULT 45d8ae070 audit 8 PASS, held until HUD SENT. FIX-OUTAGE-NOT-COUNTED fix 1 READY 81295f45a, audit 2 (Astra) sent 20:10Z; still to do there: come-back time in local time, not UTC; browser specs run here on the Mac; rejected twice = simplify. Hourly cron at :17. Use shas from ls-remote or origin/<branch>, FETCH_HEAD is shared.
OPEN DECISIONS (Ro): refill SerpApi (free runs find no people)? 0.4.8 window test; major field.
DON'T REDO: held units before HUD SENT; third patches; student 69665b4d; prod data; any merge during FREEZE.
POINTERS: .planning/STATE.md ## Active Resume Point; ml intrn-flow
===
