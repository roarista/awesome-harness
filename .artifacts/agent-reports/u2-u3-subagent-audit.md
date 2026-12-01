# U2 + U3 — SubagentStart rules hook + codex-audit persistence (2026-10-20)

## Files
- NEW hooks/subagent-rules.py (hook + --selftest flag; chose flag over a separate .sh as smaller)
- templates/settings.json: SubagentStart entry (no matcher), after PreCompact
- agents/codex-audit.md: wrapper runs VERIFY (perl alarm 300s; macOS has no timeout), pastes 'VERIFY OUTPUT (run by wrapper)', Codex told no temp files/heredocs; after run writes <root>/.artifacts/agent-reports/<task>-audit.md + finding.sh record; REPORT line added to return contract; old ledger paragraph folded into it; model pins kept.

## Decisions / notes
- Hook uses _hookout.exit_if_product + inject (house style; suppressOutput). Any exception incl. missing _hookout -> silent exit 0.
- .artifacts/agent-reports is NOT gitignored, so the report file shows in git status; hard rule 5 now exempts it explicitly.
- Not registered live in ~/.claude/settings.json and not copied to ~/.claude/hooks (orchestrator owns that).

## VERIFY (real output)
```
$ python3 hooks/subagent-rules.py --selftest
PASS codex right lines
PASS codex block <=900 bytes, <=12 lines (699 B)
PASS opus48-audit right lines
PASS opus48-audit block <=900 bytes, <=12 lines (656 B)
PASS Explore gets nothing
PASS garbage JSON exit 0, silent
rc=0
$ python3 -c 'import json;json.load(open("templates/settings.json"))'
rc=0
$ echo {...codex...} | python3 hooks/subagent-rules.py
{"suppressOutput": true, "hookSpecificOutput": {"hookEventName": "SubagentStart", "additionalContext": "Harness rules:
- Ponytail: smallest diff, stdlib first, no unrequested files or abstractions.
- No source file over 200 lines; a file already over must not grow (the git ratchet blocks it).
- Never edit .northstar.md, .now.md, .planning/ or settings; the orchestrator owns them.
- VERIFY = run the commands and paste real output; a claim without output counts as not done.
- TypeScript: pre-commit runs `trellis audit --baseline`; run it yourself before handing back.
- Full report to .artifacts/agent-reports/<task>.md (read-only sandbox: put it in your reply); return <=8 lines.
- Navigate first: graphify query|explain, `python3 ~/.claude/tools/l1.py`, skeleton.py, semgrep, rg; then whole files."}}
valid JSON
     814
$ wc -l hooks/subagent-rules.py agents/codex-audit.md
      69 hooks/subagent-rules.py
     171 agents/codex-audit.md
     240 total
$ git diff --stat -- agents/ hooks/ templates/ ; git status --porcelain -- agents/ hooks/ templates/
 agents/codex-audit.md   | 50 +++++++++++++++++++++++++++++--------------------
 templates/settings.json | 10 ++++++++++
 2 files changed, 40 insertions(+), 20 deletions(-)
 M agents/codex-audit.md
 M templates/settings.json
?? hooks/subagent-rules.py
--- persistence smoke test (temp git repo, ~/.claude/tools/finding.sh): alarm 2 on sleep 5 -> exit=142; exit 3 -> exit=3; report file + finding.sh get both returned the 2-line output verbatim (id 203446-66359, temp repo deleted)
```
- Note: the newlines shown inside the JSON above come from zsh `echo` expanding 
 when displaying it. The real stdout is one line with escaped 
 (json.tool parses it; 814 bytes).

## Fix round 1 (Codex REJECT, 4 findings)
- F1: rules 2+5 now name exactly two sanctioned writes: report file under .artifacts/agent-reports/ and the .findings/ ledger via finding.sh record.
- F2: step 4 validates the slug against ^[a-z0-9]+(-[a-z0-9]+)*$ (max 64) before any redirect, falling back to audit-$(date +%H%M%S); the REPORT line uses $task.
- F3: the hook returns silently when CLAUDE_CODE_ENTRYPOINT starts with 'sdk' (any cwd) unless HARNESS_HOOKS=on (same override as _hookout; _hookout.py unchanged). Harness background jobs run as entrypoint=cli (checked in this job), so they still get the rules. New selftest case.
- F4: rule 6 is now: Full report to .artifacts/agent-reports/ (auditors: <task>-audit.md; read-only sandbox: in your reply); follow your agent's return contract.
```
$ python3 hooks/subagent-rules.py --selftest
PASS codex right lines
PASS codex block <=900 bytes, <=12 lines (729 B)
PASS opus48-audit right lines
PASS opus48-audit block <=900 bytes, <=12 lines (686 B)
PASS Explore gets nothing
PASS sdk-cli parent, repo cwd: nothing
PASS garbage JSON exit 0, silent
rc=0
$ echo {codex} | python3 hooks/subagent-rules.py | python3 -m json.tool ; wc -c
valid JSON
     844
Harness rules:
- Ponytail: smallest diff, stdlib first, no unrequested files or abstractions.
- No source file over 200 lines; a file already over must not grow (the git ratchet blocks it).
- Never edit .northstar.md, .now.md, .planning/ or settings; the orchestrator owns them.
- VERIFY = run the commands and paste real output; a claim without output counts as not done.
- TypeScript: pre-commit runs `trellis audit --baseline`; run it yourself before handing back.
- Full report to .artifacts/agent-reports/ (auditors: <task>-audit.md; read-only sandbox: in your reply); follow your agent's return contract.
- Navigate first: graphify query|explain, `python3 ~/.claude/tools/l1.py`, skeleton.py, semgrep, rg; then whole files.
$ slug guard (bash, exact lines from agents/codex-audit.md step 4)
../../victim -> audit-203912
good-slug -> good-slug
UPPER -> audit-203912
$ python3 -c json.load(templates/settings.json)
rc=0
$ wc -l
      70 hooks/subagent-rules.py
     173 agents/codex-audit.md
     243 total
$ git diff --stat / status -- agents/ hooks/ templates/
 agents/codex-audit.md   | 52 ++++++++++++++++++++++++++++++-------------------
 templates/settings.json | 10 ++++++++++
 2 files changed, 42 insertions(+), 20 deletions(-)
 M agents/codex-audit.md
 M templates/settings.json
?? hooks/subagent-rules.py
```

## Fix round 2 (Codex REJECT round 2)
- HIGH: scripts/merge_settings.py HOOKS now has "SubagentStart": [("", python3 "$HOME/.claude/hooks/subagent-rules.py")], so install.sh:92 registers it. install.sh:78 (cp -R hooks/.) already copies the file. ensure_hook dedupes per matcher, so re-runs add nothing.
- MEDIUM: the hook acts only when hook_event_name == "SubagentStart". New selftest case (Stop payload, agent_type=codex) prints 0 bytes; the other selftest payloads now carry hook_event_name.
```
$ python3 hooks/subagent-rules.py --selftest
PASS codex right lines
PASS codex block <=900 bytes, <=12 lines (729 B)
PASS opus48-audit right lines
PASS opus48-audit block <=900 bytes, <=12 lines (686 B)
PASS Explore gets nothing
PASS Stop payload, agent_type=codex: 0 bytes
PASS sdk-cli parent, repo cwd: nothing
PASS garbage JSON exit 0, silent
rc=0
sample codex: valid JSON, 844 bytes
$ merge_settings.py on a COPY of ~/.claude/settings.json ($CLAUDE_JOB_DIR/tmp/merge-test), never the real file
before: SubagentStart subagent-rules entries = 0
  backed up existing settings → settings.json.bak.1792546955
  merged 1 new entries, removed 0 retired (idempotent).
after run 1: 1
  backed up existing settings → settings.json.bak.1792546955
  merged 0 new entries, removed 0 retired (idempotent).
after run 2: 1
[{"matcher": "", "hooks": [{"type": "command", "command": "python3 \"$HOME/.claude/hooks/subagent-rules.py\""}]}]
$ wc -l
      70 hooks/subagent-rules.py
     173 agents/codex-audit.md
     141 scripts/merge_settings.py
     384 total
$ git status --porcelain -- agents/ hooks/ templates/ scripts/
 M agents/codex-audit.md
 M scripts/merge_settings.py
 M templates/settings.json
?? hooks/subagent-rules.py
```
