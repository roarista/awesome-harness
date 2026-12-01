# scout-prior-memory — builder report (2026-10-04)

Verdict: PASS. Not committed. Full script NOT run.

## Change
tools/run-harness-scout.sh (60 -> 66 lines), inserted right after the PROMPT assignment (it appends to PROMPT, so it must follow it):

```bash
# --- memory: 3 newest prior reports (regular files, not today), newest first by filename date ---
PRIOR="$(for f in "$HOME"/Downloads/HARNESS_SCOUT_*.md "$HOME"/Downloads/_inbox-harness/HARNESS_SCOUT_*.md; do
  [ -f "$f" ] && [[ "$f" != *"HARNESS_SCOUT_$DATE"* ]] && echo "${f##*/} $f"
done | sort -r | head -3 | cut -d' ' -f2- | tr '\n' ' ')"
[ -n "$PRIOR" ] && PROMPT="$PROMPT Before writing the shortlist, read these prior scout reports and do NOT re-propose items already in their Ranked build-next shortlist unless you have new evidence (say what is new): ${PRIOR% }"
```
Sort key = basename, so the date in the filename decides order no matter which directory the file is in. `-f` drops the `_evidence` directory (and any literal unmatched glob). The `*HARNESS_SCOUT_$DATE*` exclusion also drops today's `_runN` variants.
Copied to ~/.claude/tools/run-harness-scout.sh.

## Defect caught during verify
The first version used `case ... in pat) ;; esac` inside `$(...)`. macOS /bin/bash 3.2.57, which launchd uses through the shebang, misparses that ("syntax error near unexpected token `newline'"), and **`bash -n` passed anyway** because 3.2 does not parse inside command substitutions. PRIOR would have come out empty with stderr noise. I replaced it with a `[[ ]]` test. Lesson: `bash -n` is not proof for code inside `$(...)` on bash 3.2. Run the snippet itself.

## Verification (real output, /bin/bash 3.2.57)
1. `bash -n tools/run-harness-scout.sh` -> no output, rc=0.
2. Snippet standalone, DATE=2026-10-04:
```
/Users/rodrigoarista/Downloads/_inbox-harness/HARNESS_SCOUT_2026-09-28.md
/Users/rodrigoarista/Downloads/_inbox-harness/HARNESS_SCOUT_2026-09-21.md
/Users/rodrigoarista/Downloads/_inbox-harness/HARNESS_SCOUT_2026-08-31.md
```
evidence hits: 0. 09-28 exists (filed in _inbox-harness), so it is the "newer one" the spec allowed for.
   2b. DATE=2026-09-28 (checks the today exclusion) -> 09-21, 08-31, 08-24.
3. HOME=<empty mktemp dir> -> `PRIOR=[] PROMPT=[ORIG]`, rc=0.
4. `diff tools/run-harness-scout.sh ~/.claude/tools/run-harness-scout.sh` -> no output, rc=0.

## Risk
- Low. With no prior reports, the `[ -n ] &&` line returns 1. The script has no `set -e`, so that is harmless.
- If the same report sits in both dirs, it can appear twice among the 3. Cosmetic only.
- The prompt grows by about 300 chars.
