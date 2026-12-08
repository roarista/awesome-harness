# U19 verify-precheck (branch: unit/U19-verify-precheck)
CONTEXT: U13 took 3 audit rounds because the spec's own VERIFY could not fail (count off by one; echo-only line). tools/verify-run.sh (118 lines) runs a spec's VERIFY block and writes .artifacts/receipts/<unit>.json; tests/test_verify_run.sh covers it.
REUSE: verify-run.sh block parser and receipt writer.
CHANGE: tools/verify-run.sh + tests/test_verify_run.sh: new `--precheck <spec>` mode that runs the VERIFY lines on the CURRENT tree before any build and prints per line `RED [n] cmd` or `GREEN [n] cmd`, then a summary. Exit 0 when at least one line is RED (a meaningful spec whose work isn't done yet); exit 5 with "PRECHECK: all VERIFY lines already pass; spec cannot detect missing work" when all are GREEN. Also flag (warn, not fail) any VERIFY line that is only `echo`/`printf` or ends in `; echo ...` / `|| true`. Does not write a receipt. Keep file <=200 lines.
FIX ROUND 1 (audit u14-u19-audit.md U19, MEDIUM): tools/verify-run.sh:92 unfailable-line warning misses `echo "a;b"`, `false; echo "a;b"`, `false || true # c` (quoted punctuation, trailing comments). Strip quoted strings and trailing comments before matching; add those 3 cases to tests/test_verify_run.sh. Continue on the existing branch.
OUT-OF-SCOPE: default verify-run mode behaviour, audit-prompt.sh, ~/.claude copies.
GOAL: the orchestrator can prove a spec's VERIFY is fallible before dispatch.
VERIFY:
```bash
bash tests/test_verify_run.sh
tools/verify-run.sh --precheck .planning/units/U17-dispatch-push-gate.md; test $? -eq 0
test $(wc -l < tools/verify-run.sh) -le 200
grep -q 'PRECHECK' tools/verify-run.sh
```
