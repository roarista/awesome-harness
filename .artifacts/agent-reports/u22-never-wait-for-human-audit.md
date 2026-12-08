# U22 never-wait-for-human audit (Claude sonnet via opus, cross-family; builder Codex cloud)
VERDICT: PASS. Checklist 1-6 MET; 34/34 tests, subagent-rules selftest clean. awk attacked with %, \, &, quotes, indented/mid-line markers: correct. Mutations on prompt, BLOCKED branch, rule 9 all fail tests.
LOW (accepted, harmless): removing `exit` in the QUESTION awk rule survives tests (first QUESTION still wins via `found`).
