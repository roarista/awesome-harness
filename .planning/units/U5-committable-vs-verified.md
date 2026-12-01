# U5 committable-vs-verified (branch: unit/U5-committable-vs-verified)
CONTEXT: tools/git-hooks/pre-commit:82-91 runs check-all --fast; --fast skips the tests stage (tools/check-all/check_all.sh:358); timeout rc 142 passes with WARN (:84-87, Ro ruling, keep). Nothing tells the committer that passing is not verification. Receipts live in .artifacts/receipts/<spec>.json from tools/verify-run.sh. Trim report §4 rows 2-4.
REUSE: existing echo style "pre-commit: ..." to stderr; tools/git-hooks/test_pre_commit.sh harness.
CHANGE: tools/git-hooks/pre-commit only: after check-all --fast succeeds print "pre-commit: COMMITTABLE (check-all --fast; tests stage skipped) - not VERIFIED"; on timeout print "... COMMITTABLE (check-all timed out) - UNVERIFIED". If any staged path is under .planning/units/*.md OR the commit is on a unit/* branch: look for .artifacts/receipts/<unit-spec-basename>.json; print "pre-commit: VERIFIED by receipt <path> (PASS)" when status PASS, else "pre-commit: UNVERIFIED (no PASS receipt; run tools/verify-run.sh <spec>)". Warn only, never block (exit codes unchanged). Net growth <=20 lines. Add cases to tools/git-hooks/test_pre_commit.sh: fast pass prints COMMITTABLE and not VERIFIED; unit branch with PASS receipt prints VERIFIED; without receipt prints UNVERIFIED.
OUT-OF-SCOPE: check_all.sh, hooks/check-all-commit-gate.sh, commit-msg, trellis section, any blocking behaviour change.
GOAL: a commit message/log can never read "verified" unless a PASS receipt exists.
VERIFY:
```bash
bash -n tools/git-hooks/pre-commit
bash tools/git-hooks/test_pre_commit.sh
bash tools/git-hooks/test_gates2.sh
```
