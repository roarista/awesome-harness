# awesome-harness — State
Canonical policy: .northstar.md. History: STATE-ARCHIVE.md, then STATE-ARCHIVE-2026-10-21.md (verbatim).

## Active Resume Point
2026-11-30: cloud builders live. U1 verify-run, U2 spec-lock, U3 dispatch-cloud merged (cb0571c), audited, copied to ~/.claude.
Next: U4-U6 specs in .planning/units/ dispatched to Claude cloud 2026-11-30 (ids in .artifacts/cloud-dispatch.log / .now.md). On branches pushed: tools/verify-run.sh each spec, codex-audit, merge, mirror ~/.claude. Bugs: dispatch-cloud `script` fails without TTY (bg jobs; pty workaround used); `git commit -a` + check-all base_command corrupts temp index.
