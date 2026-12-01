VERDICT: PASS WITH FIXES

- MEDIUM — tests/test_index_leak.sh:39 — Any nonzero bad-case commit passes; bad.log is never checked for the leak diagnostic. An unrelated hook failure can produce false green. Require the expected "invalid object" diagnostic and evidence the base command executed.
- LOW — tests/test_index_leak.sh:16 — Both inner temp repos escape $T cleanup. Create them beneath $T or explicitly remove them.

Checklist:
- (a) MET — unset + comment precede every git call: tools/git-hooks/test_gates.sh:5, test_gates2.sh:5, test_pre_commit.sh:4; tests/test_audit_prompt.sh:3, test_dispatch_cloud.sh:4.
- Real hook/installer fixture: MET — tests/test_index_leak.sh:16–29.
- (b) Good variant: MET — :33–36.
- (b) Bad variant fails specifically from leakage: UNCLEAR — :38–40 checks exit status only.
- (b) Cannot green on broken hook: UNMET — :39 accepts incidental failure.
- (c) fsck: MET — :30, :36.
- (d) scope: MET — exactly six authorized files; receipts untracked only.
- GOAL: MET by inspection for the five scripts; regression proof needs the diagnostic assertion.

VERIFIED: VERIFY exit 0 (3/0, 19/0, 37/0) per .artifacts/receipts/U9-index-leak.json:11–26. Read-only; no files changed.

--- wrapper VERIFY (run by dispatcher, exit codes):
bash tests/test_index_leak.sh -> index-leak: 3 passed, 0 failed, exit=0
bash tools/git-hooks/test_gates2.sh -> 19 passed, 0 failed, exit=0
bash tools/git-hooks/test_pre_commit.sh -> 37 passed, 0 failed, exit=0
git diff --name-only origin/main...HEAD -> 6 files, all in CHANGE scope
audit-prompt receipt: RECEIPT MISSING per packet; receipt exists untracked at .artifacts/receipts/U9-index-leak.json
