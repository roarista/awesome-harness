# TEAM-HARNESS-1228: team-lead harness + three scout items (branch: unit/team-harness-1228)

You are the LEAD. Rules: docs/team-leads.md (all of it applies). Repo is PUBLIC: never name private projects, clients, people or private paths in tracked files or commits.
Hook and tool files in this repo mirror ~/.claude/hooks and ~/.claude/tools. Build them here. Installing on the Mac is main's job: list it as `NEEDS-MAC: <exact copy/load commands>`.
Ponytail: stdlib only, fewest files, shortest diff. Every hook fails open, prints nothing when there is nothing useful to say, and comes with a runnable selftest.

## CONTEXT
Ro wants one main chat that keeps track of everything Ro says and sends each project to one cloud team lead. The lead runs its own sub-agents on Codex cloud (Claude cloud when Codex has no room). docs/team-leads.md and tools/dispatch-cloud.sh already exist. What is missing is lead-to-sub-agent fan-out from inside a cloud lead, a tracker for main, and evidence from public projects.

## CHANGE
1. RESEARCH (sub-agent). Find 5-8 public GitHub repos that do orchestrator -> team lead -> sub-agents for coding agents (Claude Code / Codex). Examples include claude-flow-style swarms, Claude Code agent teams/subagents, and Codex cloud orchestrators. For each, record the URL, the last commit date, how a lead spawns workers, how state and questions flow back, and one idea worth stealing. Mark anything that needs an API key, a server or a VM as NON-FIT: subscription only, low-CPU Mac. Write docs/research/team-architecture-1228.md in at most 80 lines, ending with a ranked steal list.
2. TEAM HARNESS. Apply the top 1-3 steals that fit. Minimum:
   (a) A documented, tested way for a cloud lead to start its own sub-agents. Reuse dispatch-cloud.sh if a cloud session can run it. If it can't, document the in-session sub-agent route instead.
   (b) tools/team-board.sh. It prints one line per open lead and sub-agent branch (state, age, last READY/QUESTION/BLOCKED/DONE) so main tracks everything with one command. Reuse dispatch-cloud.sh --status logic; do not duplicate it.
   (c) A docs/team-leads.md update covering whatever changed. Keep it at most 25 lines.
3. FLOW CHECK OFF THE LLM. Add tools/flow-check-cron.sh plus a launchd plist template (hourly). It runs a configurable sweep script (path from an env var or arg, default ~/.claude/tools/flow/sweep.sh), diffs against the last output, and alerts (macOS notification via osascript plus an append to a log) only on a new QUESTION/BLOCKED/READY line or a sweep failure. Nothing is printed and nothing is sent when nothing changed.
4. SKILL SUGGEST. First check for an existing push-retrieval hook (grep recall-inject, retrieve.sh) and wire it if it fits. Otherwise add hooks/skill-suggest.py (UserPromptSubmit). It matches the prompt against skill names and descriptions in ~/.claude/skills/*/SKILL.md frontmatter, suggests at most 2 skills only on a strong match, adds at most 200 bytes, and never blocks.
5. CROSS-SESSION CHATTER. Measure first: count the uds:/tmp/cc-socks message turns in a sample of transcripts if available; if not, reason from the hook code. Build a digest/batch only if the evidence says it saves turns. Otherwise write a 5-line finding in the research doc and skip.

## GOAL
Main can run one command to see every lead and sub-agent. A lead can fan out to sub-agents in the cloud. The hourly flow check costs zero LLM calls. Skills get suggested without manual invocation.

## VERIFY
Selftests for every new hook/tool pass. `bash tools/team-board.sh` runs clean with no branches. flow-check-cron.sh is silent on a second identical run and alerts on an injected BLOCKED line. Last commit: DONE or READY-TO-MERGE, plus NEEDS-MAC lines.
