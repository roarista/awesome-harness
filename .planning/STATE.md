# awesome-harness — State
Canonical policy: .northstar.md. History (local only): STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md.

## Active Resume Point
2026-12-14 00:30Z: this chat manages Proj flow for Ro (does not build). Goal: no bottlenecks, constant pushes, parallel cloud builders (10 PER CHAT; gates/audits don't count), merges one at a time via SELF-SERVE queue (job-tmp merge-queue.md, 63 entries; backup .artifacts/drafts/proj-flow/).
Live loop (user re-sends prompts): 5-min check = sonnet agent, prompt job-tmp check5.md + since-time + Extra context, ID a2831173; hourly look = 2 sonnet agents (A home+pricing, B start/legal). flow_watch.py: re-arm after every exit; its NOTHING-UNDER-TEST ignores gate/-AUDIT pushes (false alarms).
State 00:29Z: merges through #801 (main 56e6ceb5, live). Ro acted during a 20:50-00:20Z session gap: #802 LANDING-ORDER now non-draft; FORM-ON FIX2, LANDING-COPY, ASKED-SEARCH-FIRST, SEND-GAP, PASSES-UNLIMITED, SEMGREP-ROOM, f2 CARDS-POLISH all building. Open: #798 finished check, #782 FORM-ON, #779 STORY-SMOOTH.
Ro 12-14 model rule: newest only (Opus 5.5 / Sonnet 5.5; GPT gpt-6.2-sol or gpt-6.3-astra). Done: fmr cards pruned (commit pending audit MODEL-RETIRE-1214), ~/.claude/agents + repo agents/ repinned. Pending: Proj .harness/AGENTS.md/docs/HARNESS.md:132 still say gpt-6.1-sol (proj 3 wants Ro's direct OK); f4 session unreachable for the notice.
Next: run the 5-min check with a fresh since-time; verify #802 lands one at a time; Ro: Store upload needs Google re-verify, Proj doc repin OK, cancel stuck sessions, scrub before push.
## Queued work from the prior resume point
2026-12-08: U1-U11 merged (cloud-built, audited); router prints DISPATCH: cloud (live). U12 trim abandoned; awesomeharness got tool pointers instead.
Next (Ro 2026-12-08): 1) verify every terminal builds in cloud (transcript census); 2) cloud nudge = warning + how-to, no block; 3) prune 31 SAFE paths (.artifacts/agent-reports/cleanup-verify-*.md); 4) IG saved 'coding' videos via Claude in Chrome -> subagent dissection -> plan /awesomeharness coding instructions (Trellis etc.).

- 2026-12-08: U13-U19 merged (audits: .artifacts/agent-reports/u13-*-r3-audit.md, u14-u19-*audit.md). Cloud stall root cause = no push gate in dispatch prompt (fixed U17). Codex cloud: CLI reads only legacy envs; awaiting Ro's route choice.
- 2026-12-08: U20 merged — Codex Cloud dispatch via `codex --cloud` pty (cloud exec --env only sees legacy envs). Research: .artifacts/agent-reports/codex-cloud-research-*.md.
