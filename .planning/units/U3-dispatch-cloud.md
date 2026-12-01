# U3 dispatch-cloud (branch: unit/U3-dispatch-cloud)
CONTEXT: `claude --cloud` refuses non-TTY; working launch is `script -q /dev/null claude --cloud "<task>"` from the repo dir; it clones the PUSHED branch (mulch convention in .mulch/expertise/harness.jsonl). Codex: `codex cloud exec --env <ENV_ID> "<task>"`.
REUSE: tools/route-model.sh output format (AGENT:/MODEL: lines).
CHANGE: new tools/dispatch-cloud.sh <spec.md> [--codex ENV_ID] [--dry-run] (<=100 lines): require clean-enough state (spec file committed and branch pushed: `git status --porcelain -- <spec>` empty and `git rev-list @{u}..HEAD` empty, else exit 3 with message). Build prompt = "Read and execute the unit spec at <spec path> exactly (SPEC-SHA: <sha256>). Work on branch <name from spec header '(branch: X)'>, create it if missing, push it. Rules: ~/.claude/CLAUDE.md. Finish by printing the VERIFY output." Claude path: run launch via script, capture `session_[A-Za-z0-9]+` from output (kill after 30s), append "- <ts> <session|task id> <spec>" to .artifacts/cloud-dispatch.log and print it. Codex path: codex cloud exec, print task id. --dry-run prints the command only. Plus tests/test_dispatch_cloud.sh exercising --dry-run and the unpushed-branch refusal (use a temp git repo).
OUT-OF-SCOPE: no hooks/settings; no real launches in tests.
GOAL: one command sends a spec to a cloud builder.
VERIFY:
```bash
bash -n tools/dispatch-cloud.sh
bash tests/test_dispatch_cloud.sh
```
