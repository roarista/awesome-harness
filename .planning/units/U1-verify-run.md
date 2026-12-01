# U1 verify-run (branch: unit/U1-verify-run)
CONTEXT: Builders claim "tests pass" without proof (.mulch/expertise/harness.jsonl:9). Specs live in .planning/units/<id>.md with a fenced block under a "VERIFY:" heading.
REUSE: plain bash + python3 stdlib only. Mirror style of tools/route-model.sh.
CHANGE: new tools/verify-run.sh <spec.md> (<=120 lines). Extract every line of the ```bash block after "VERIFY:"; run each with `bash -o pipefail -c` from repo root, 300s cap per command when `timeout` exists. Write .artifacts/receipts/<spec-basename>.json: {spec, spec_sha256, tree (git rev-parse HEAD + "dirty" flag), ts, results:[{cmd, exit, secs, tail (last 40 lines)}], status}. status = PASS only if every exit==0 and at least one command ran; no VERIFY block or zero commands = UNVERIFIED; else FAIL. Exit 0 on PASS, 1 FAIL, 2 UNVERIFIED. Plus tests/test_verify_run.sh covering the 3 statuses with temp spec files.
OUT-OF-SCOPE: no hooks, no settings, no other files.
GOAL: a receipt is the only proof a unit was tested.
VERIFY:
```bash
bash -n tools/verify-run.sh
bash tests/test_verify_run.sh
```
