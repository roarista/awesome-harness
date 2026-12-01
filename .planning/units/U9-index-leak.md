# U9 index-leak (branch: unit/U9-index-leak)
CONTEXT: `git commit -a` in this repo fails with "invalid object 100644 0967ef42... for '.check-all.json'". During `commit -a` git exports GIT_INDEX_FILE (a temp index of the outer repo) to hooks; pre-commit runs check-all whose base_command (.check-all.json) runs tools/git-hooks/test_gates2.sh, which builds temp repos with `git init` (line 38) and `git add` — those writes land in the OUTER temp index with blobs from the temp repo's object db. Same pattern in tools/git-hooks/test_gates.sh, tools/git-hooks/test_pre_commit.sh, tests/test_audit_prompt.sh, tests/test_dispatch_cloud.sh.
REUSE: nothing new; one line per script.
CHANGE: at the top of each of those 5 test scripts (after the shebang/set line) add `unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_OBJECT_DIRECTORY` with a one-line comment why. Add tests/test_index_leak.sh: temp repo with the real tools/git-hooks/pre-commit installed (via tools/git-hooks/install.sh) and a .check-all.json whose base_command runs a script that does `cd $(mktemp -d) && git init -q && echo x>f && git add f`; modify a tracked file and run `git commit -qam t`; assert exit 0 and `git fsck --no-dangling` clean. It must fail if the base_command script lacks the unset (prove it by running a variant without the unset and expecting failure).
OUT-OF-SCOPE: check_all.sh, pre-commit hook logic, anything else.
GOAL: `git commit -a` works in repos whose hook tests build temp git repos.
VERIFY:
```bash
bash tests/test_index_leak.sh
bash tools/git-hooks/test_gates2.sh
bash tools/git-hooks/test_pre_commit.sh
```
