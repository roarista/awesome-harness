# U4 auditor-checklist (branch: unit/U4-auditor-checklist)
CONTEXT: agents/opus.md:22-41 and agents/codex-audit.md:65-96 tell the auditor to "check the diff against EVERY line of the spec" in prose; no checklist, no receipt, no file-plan check. Trim report §3 row 6 (.artifacts/agent-reports/harness-trim-2026-11-30.md): auditor needs a binding requirement matrix. tools/verify-run.sh writes .artifacts/receipts/<spec-basename>.json (exit 0 PASS/1 FAIL/2 UNVERIFIED).
REUSE: tools/verify-run.sh receipt; spec header format in .planning/units/TEMPLATE.md (CHANGE lists files, OUT-OF-SCOPE).
CHANGE: (1) new tools/audit-prompt.sh <spec.md> [base-ref] (<=80 lines): prints to stdout an audit packet = spec path + sha256; "CHECKLIST" with one numbered line per CHANGE/GOAL/VERIFY sentence (split on '. ' and ';'), each to be answered MET/UNMET/UNCLEAR with file:line; receipt JSON contents or "RECEIPT: MISSING"; `git diff --stat <base>...HEAD` and full diff; "OUT-OF-PLAN FILES:" = changed paths not mentioned anywhere in the spec text (exclude .artifacts/, .mulch/, .now.md, .planning/STATE.md). Default base-ref = merge-base with origin/main. (2) agents/opus.md and agents/codex-audit.md: add one short step (<=4 lines each) "If given a spec path, run tools/audit-prompt.sh <spec> and answer every CHECKLIST line; any OUT-OF-PLAN file or RECEIPT MISSING/FAIL = REJECT." (3) tests/test_audit_prompt.sh: temp git repo with a spec + 3 planted cases: (a) clean in-plan change -> no out-of-plan files; (b) extra unplanned file -> listed under OUT-OF-PLAN; (c) no receipt -> "RECEIPT: MISSING".
OUT-OF-SCOPE: hooks, settings, router, verify-run.sh internals, other agents.
GOAL: every audit gets the same machine-built checklist+receipt+diff and out-of-plan files are named mechanically.
VERIFY:
```bash
bash -n tools/audit-prompt.sh
bash tests/test_audit_prompt.sh
grep -q "audit-prompt.sh" agents/opus.md && grep -q "audit-prompt.sh" agents/codex-audit.md
```
