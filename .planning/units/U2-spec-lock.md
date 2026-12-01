# U2 spec-lock (branch: unit/U2-spec-lock)
CONTEXT: hooks/agent-gate.py:70-77 only checks spec label headings; builders drift and self-decide (BUILDER_STANDARD.md:14 "pick the least-invasive reading").
REUSE: existing reason() and LABELS in hooks/agent-gate.py; its --selftest.
CHANGE: (1) hooks/agent-gate.py: for agent codex/claude, ALSO accept a prompt that contains `SPEC-FILE: <path>` + `SPEC-SHA: <sha256>`; when SPEC-FILE is present, deny if the file is missing or its sha256 differs ("spec changed since dispatch; re-approve"). Keep label check as fallback. Add selftest cases: good sha passes, wrong sha denied, missing file denied. (2) BUILDER_STANDARD.md:14 replace with: "If the spec is ambiguous or the plan must change (API, schema, files, scope), stop and return PLAN_CHANGE_REQUIRED: <reason>. Do not decide yourself." (3) new .planning/units/TEMPLATE.md with headings CONTEXT/REUSE/CHANGE/OUT-OF-SCOPE/GOAL/VERIFY (VERIFY = ```bash block).
OUT-OF-SCOPE: settings.json, other hooks, file splits.
GOAL: a dispatched spec can't silently change; builders escalate instead of deciding.
VERIFY:
```bash
python3 hooks/agent-gate.py --selftest
grep -q PLAN_CHANGE_REQUIRED BUILDER_STANDARD.md
test -f .planning/units/TEMPLATE.md
```
