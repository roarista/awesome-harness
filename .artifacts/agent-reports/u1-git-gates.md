# U1 — strict-mode git gates (2026-10-20)

VERDICT: DONE (uncommitted, as instructed)

## Change
Strict mode = `.harness` at repo root (existence only). Strict: gates BLOCK. Elsewhere: loud stderr WARN. Bypass: `git commit --no-verify`.

- `tools/git-hooks/pre-commit` (78 -> 133 lines). Adds `STRICT`, a `gate MSG` helper (block or warn), `STAGED` (`--diff-filter=ACMR`), and `SRC` (staged minus `docs/`, `*.md`, `.planning/`, `.artifacts/`).
  - check-all: missing `.check-all.json` -> strict BLOCK "strict repo (.harness) requires .check-all.json"; non-strict prints the old line to stderr as `WARN`. Timeout path unchanged.
  - trellis: staged `.ts/.tsx` + `trellis` on PATH -> `trellis audit . --json --quiet --out .artifacts/trellis/current.json [--baseline .artifacts/trellis/baseline.json]` under `run_group_timeout ${TRELLIS_TIMEOUT:-120}`. The JSON it prints to stdout is discarded because the report goes to `--out`. rc 2 -> gate. rc 0 -> `cp current baseline` (prints "trellis: baseline created" the first time). rc 0 with no report written -> WARN, baseline left alone. Other rc or timeout (142) -> WARN "tool error, not a policy verdict", pass. Strict + staged TS + no trellis -> BLOCK.
  - .now.md: strict, SRC non-empty, `.now.md` tracked and not staged -> BLOCK "update .now.md (NOW/LAST_VERIFIED/NEXT) and stage it".
  - mulch: `.mulch/` exists, SRC non-empty, nothing under `.mulch/` staged -> one stderr line `remember: ml record <domain> ... if this commit taught something`. Never blocks.
  - Ratchet step and chain step unchanged. Trellis calls use explicit branches, not `set --`, so `"$@"` still reaches pre-commit.local.
- `tools/git-hooks/commit-msg` (NEW, 47 lines). Strict and not a merge (`MERGE_HEAD` absent). Sums `git diff --cached --numstat --no-renames` added+deleted over the same source filter, skipping binary `-` rows. If the sum is over `AUDIT_MIN_LINES` (20), it takes the last `Audit: <path>` line (comment lines ignored), resolves it absolute or repo-relative, and reads the first `VERDICT:` line. Markdown `**VERDICT:**` and `_` are tolerated. `REJECT*` -> block. `PASS`, `PASS WITH FIXES`, `PASS_WITH_FIXES` -> ok. A missing trailer, a missing or unreadable file, or any other verdict -> BLOCK with the rule printed. Chains to `commit-msg.local`.
- `tools/git-hooks/install.sh` (88 -> 102). Loops `HOOK_NAMES="pre-commit commit-msg"` with a marker per hook (`awesome-harness-<hook>-shim`), keeping the same preserve-to-.local, chain, idempotent, uninstall and tracked-refusal logic. **One new behavior:** install stops at the first refused hook, so a refused repo gets no stray commit-msg shim. The existing "tracked refusal leaves git status clean" test caught this.
- `tools/git-hooks/test_gates.sh` (NEW, 134 lines). Extra tests would push test_pre_commit.sh past 200 lines, so they live here. It uses a fake harness (real hooks plus an always-pass check_all) and a fake `trellis` first on PATH (rc read from a file; writes a unique `--out` report and records whether `--baseline` was passed). The no-trellis case runs with `PATH=/usr/bin:/bin`.
- `tools/git-hooks/test_pre_commit.sh`: unchanged.

## Verification (real output)
```
$ /bin/bash tools/git-hooks/test_pre_commit.sh | tail -1
---- 29 passed, 0 failed
$ /bin/bash tools/git-hooks/test_gates.sh | tail -1
---- 36 passed, 0 failed
bash -n OK pre-commit / commit-msg / install.sh / test_pre_commit.sh / test_gates.sh / dry_run.sh
$ wc -l tools/git-hooks/*
      47 commit-msg
      63 dry_run.sh
     102 install.sh
     133 pre-commit
     155 ratchet.py
     134 test_gates.sh
     140 test_pre_commit.sh
$ bash tools/git-hooks/dry_run.sh -n 10 .
repo               | replayed | would-block | automated?                               | check-all
.                  |       10 |           0 | no (0c/24h)                              | -
$ bash tools/git-hooks/pre-commit        # this repo, no .harness, nothing staged
pre-commit: WARN check-all skipped (no .check-all.json)
pre-commit rc=0
$ bash tools/git-hooks/commit-msg /tmp/u1msg
commit-msg rc=0
```
test_gates.sh covers: strict and no .check-all.json -> blocked; non-strict -> passes with WARN; strict source change with .now.md unstaged -> blocked, then passes once staged; docs-only -> no .now.md needed. commit-msg: big with no trailer -> blocked; REJECT (absolute path) -> blocked; missing report -> blocked; PASS (relative) -> passes; PASS WITH FIXES -> passes; 5-line change -> passes; non-strict big -> passes. trellis: rc 2 -> blocked with no baseline written; rc 0 -> baseline created; rc 0 again -> baseline advanced and `--baseline` passed; rc 2 with a baseline -> blocked, baseline unchanged; rc 1 -> WARN, pass, baseline unchanged; no trellis on PATH -> blocked; non-strict rc 2 -> WARN, pass. Installer: commit-msg shim installed; uninstall removes both shims.

## Risks / notes
- dry_run.sh only replays the ratchet, so it can't show the new gates. That's why the hooks were also run directly against this repo above. awesome-harness has no `.harness`, so nothing new blocks; it will print the check-all WARN, and the mulch reminder when source is staged.
- This repo's installed shim covers pre-commit only. commit-msg goes live in any repo only after `tools/git-hooks/install.sh <repo>` is re-run (idempotent; refreshes pre-commit too).
- trellis runs against the whole workspace (`.`), not just the staged files. On a large TS repo it may hit the 120s cap, which WARNs and passes.
- In strict repos, `.artifacts/trellis/{current,baseline}.json` are written into the working tree. Whether to track or gitignore them is left to each repo.
- test_pre_commit.sh's existing "400-line test files pass" case stages `app.spec.ts`, so on this machine the real `trellis` runs there (non-strict, WARN at worst). Not made hermetic, because that file was left unchanged.
- The verdict parser reads only the first `VERDICT:` line in the report.

## Fix round 1 (after the Codex gpt-6.1-sol REJECT)
1. HIGH, commit-msg verdict spoofing. Only VERDICT lines anchored at line start count (`^[[:space:]]*(\*\*)?[[:space:]]*VERDICT:`). If ANY anchored VERDICT is REJECT, the commit is blocked; otherwise the first one must be PASS / PASS WITH FIXES. Test F1: a report with `> Example: VERDICT: PASS` followed by `VERDICT: REJECT` -> blocked.
2. HIGH, env bypass. `AUDIT_MIN_LINES` is no longer read at all. The threshold comes from an optional `audit_min_lines=N` line in `.harness`, default 20. Tests F2: `AUDIT_MIN_LINES=999999` with a big change and no trailer -> blocked; `audit_min_lines=100` in .harness -> a 30-line change needs no trailer.
3. HIGH, deletions. pre-commit's `STAGED` now uses `--diff-filter=ACMRD`, so deletions count for the .now.md source check and the TS trigger. The ratchet is separate and unchanged. Tests F3: deleting only a source file with .now.md unstaged -> blocked; deleting a .ts file runs trellis (rc 2 -> blocked).
4. HIGH, missing harness hook. Both shims (written by install.sh) now exit 1 with `BLOCKED: harness hook missing at <path>` when the repo root has `.harness`; otherwise the old WARN-and-pass. Tests F4: strict with AWESOME_HARNESS pointing at a missing dir -> blocked; non-strict -> WARN and pass.
5. MEDIUM, partial install. `do_hook` gained a `check` phase that runs only the refusal checks and writes nothing. In install mode, `do_repo` runs the check for every hook first and only then writes. Test F5: a hooksPath repo with a tracked foreign commit-msg and no pre-commit -> REFUSED, no pre-commit written, `git status` clean.

Verification (real run, not sandboxed):
```
/bin/bash tools/git-hooks/test_pre_commit.sh  -> ---- 29 passed, 0 failed
/bin/bash tools/git-hooks/test_gates.sh       -> ---- 49 passed, 0 failed
bash -n OK: pre-commit commit-msg install.sh test_pre_commit.sh test_gates.sh
wc -l: commit-msg 58, install.sh 110, pre-commit 134, test_gates.sh 168, test_pre_commit.sh 140
this repo (no .harness): pre-commit rc=0 (check-all WARN only), commit-msg rc=0
```
Note: shims already installed elsewhere keep the old missing-hook behavior until `install.sh <repo>` is re-run, which refreshes them.

## Fix round 2 (after the Codex re-audit REJECT)
1. HIGH, threshold read from the working tree. commit-msg now reads `audit_min_lines` from the index (`git show :.harness 2>/dev/null`). An unstaged edit has no effect; a staged one is visible in the diff and is accepted.
2. HIGH, fenced verdicts. Before the anchored rule, `awk '/^[[:space:]]*```/ {f=!f; next} !f && !/^[[:space:]]*>/'` drops every line inside ``` fences and every `>`-quoted line. Then: any anchored REJECT blocks; otherwise the first anchored verdict must be PASS / PASS WITH FIXES.
3. MEDIUM, threshold fail-open. The value must be digits only, with no leading zero (so 0 is rejected), at most 6 digits, and ≤ 100000. Anything else -> stderr `WARN invalid audit_min_lines='<v>' ... using 20`, and the gate uses 20. This also fixes the old "integer expression expected" fail-open.
4. MEDIUM, tests. Separate cases now: F1b quoted-only PASS -> blocked; F1c fenced-only PASS -> blocked; F1d real PASS after a fenced REJECT example -> passes. F2 covers unstaged 100 -> no effect (blocked), staged invalid `1.5` / `99999999999999999999` / `0` -> blocked with a WARN, staged 100 -> a 30-line change passes. Each case now writes its own file, so a case that wrongly passes can't hide later ones.

Red before the fix (new tests run against the round-1 commit-msg, real output):
```
FAIL  F1c fenced-only 'VERDICT: PASS' -> blocked (want rc=1 got 0)
FAIL  F1d real PASS after a fenced REJECT example -> passes (want rc=0 got 1)
FAIL  F2 UNSTAGED .harness audit_min_lines=100 has no effect -> blocked (want rc=1 got 0)
FAIL  F2 staged invalid audit_min_lines=99999999999999999999 -> default 20 -> blocked (want rc=1 got 0)
---- 52 passed, 8 failed
```
After the fix (real run, not sandboxed):
```
/bin/bash tools/git-hooks/test_pre_commit.sh  -> ---- 29 passed, 0 failed
/bin/bash tools/git-hooks/test_gates.sh       -> ---- 60 passed, 0 failed
bash -n OK: pre-commit commit-msg install.sh test_pre_commit.sh test_gates.sh
wc -l: commit-msg 70, install.sh 110, pre-commit 134, test_gates.sh 184, test_pre_commit.sh 140
this repo (no .harness): pre-commit rc=0 (check-all WARN only), commit-msg rc=0
```
Note: F1b (quoted-only) was already green with the round-1 anchored parser; it would be red against the original unanchored `grep -m1 'VERDICT:'`.

## Fix round 3 (after the Codex re-audit REJECT)
1. HIGH, strictness from the working tree. Rule: strict = `.harness` in the INDEX (`git cat-file -e :.harness`) OR in the working tree, whichever is stricter. Only a staged deletion (`git rm .harness`) turns it off. The same one-line `is_strict()` sits in pre-commit and in commit-msg (which uses it for both the threshold read and the gate), and the shim inlines the identical condition in its missing-hook branch (installed via install.sh).
2. MEDIUM, `~~~` fences. The awk pre-filter opens a fence on a line starting with ``` or ~~~ (3 or more), remembers that character, and closes only on a line starting with 3 of the same character. An unterminated fence hides the rest of the file. `>`-quoted lines are still dropped. Checked by hand: a `~~~ x ```` line inside a backtick fence does not close it.

Tests added (test_gates.sh, now exactly 200 lines):
- F1e: report with only a `~~~`-fenced PASS -> blocked. F1f: a real PASS after a closed `~~~~` REJECT example -> passes.
- F6: unstaged `rm .harness` -> still blocked by the .now.md gate, by commit-msg on a big change, and by the shim when the harness hook is missing. `git rm --cached .harness` with the file still on disk -> still blocked. A staged `git rm .harness` -> commit allowed.

Verification (real run, not sandboxed):
```
/bin/bash tools/git-hooks/test_pre_commit.sh  -> ---- 29 passed, 0 failed
/bin/bash tools/git-hooks/test_gates.sh       -> ---- 67 passed, 0 failed
bash -n OK: pre-commit commit-msg install.sh test_pre_commit.sh test_gates.sh
wc -l: commit-msg 75, install.sh 111, pre-commit 136, test_gates.sh 200, test_pre_commit.sh 140
this repo (no .harness): pre-commit rc=0 (check-all WARN only), commit-msg rc=0
```
Note: test_gates.sh is at the 200-line cap, so another round of tests would need compaction or a split.

## Fix round 4 (final)
1. FIX 1 (HIGH, .now.md): strict + staged source change -> `.now.md` must be in the index after this commit (`git cat-file -e :.now.md`), otherwise BLOCK "strict repo needs a tracked .now.md". It must also be in the staged changes, otherwise BLOCK "update .now.md ... and stage it". So an absent file, an untracked one, or a staged deletion all block; a newly added and staged .now.md passes.
2. FIX 2 (HIGH, check-all runner): a missing `check_all.sh` now goes through `gate`: BLOCK in strict repos, WARN-and-pass elsewhere.
3. RULING, no logic change: the check-all timeout stays WARN-and-pass even in strict repos. A deliberate-ruling comment was added above the rc=142 branch in pre-commit.
4. RULING, no logic change: merge commits stay exempt in commit-msg. A one-line deliberate-ruling comment was added.
5. FIX 3 (MEDIUM, fence length): the awk filter records the opener's character and run length (3 or more ` or ~) and closes only on the same character with a run at least as long (CommonMark). An unterminated fence still hides the rest of the file.

New tests are in `tools/git-hooks/test_gates2.sh` (89 lines; test_gates.sh is at its 200-line cap). It copies small versions of the helpers instead of sourcing a shared file, which is less code than a shared file plus refactoring test_gates.sh. Cases: no .now.md anywhere -> blocked; untracked, unstaged .now.md -> blocked; newly staged .now.md -> passes; staged deletion -> blocked; strict + missing runner -> blocked; non-strict + missing runner -> WARN and pass; strict + check-all timeout -> WARN and pass (the ruling); `PASS / ~~~~ / ~~~ / ~~~~ / REJECT` -> blocked; REJECT nested in a `~~~~` fence + outside PASS -> passes; ``` inside an unterminated ```` -> no verdict -> blocked.
I removed a `pkill -f "sleep 30"` from the timeout test before the first run, because it could kill unrelated processes; run_group_timeout already kills the whole group.

Red proof: the round-3 fence filter on `PASS / ~~~~ / ~~~ / ~~~~ / REJECT` prints only `VERDICT: PASS` (REJECT hidden), so that commit would have passed.

Verification (real run, not sandboxed):
```
/bin/bash tools/git-hooks/test_pre_commit.sh  -> ---- 29 passed, 0 failed
/bin/bash tools/git-hooks/test_gates.sh       -> ---- 67 passed, 0 failed
/bin/bash tools/git-hooks/test_gates2.sh      -> ---- 17 passed, 0 failed
bash -n OK: pre-commit commit-msg install.sh test_pre_commit.sh test_gates.sh test_gates2.sh
wc -l: commit-msg 79, install.sh 111, pre-commit 140, test_gates.sh 200, test_gates2.sh 89, test_pre_commit.sh 140
this repo (no .harness): pre-commit rc=0 (check-all WARN only), commit-msg rc=0
```
Residual: test_gates.sh and test_gates2.sh copy a few helpers. Extracting a shared file would cost more lines than it saves now.
