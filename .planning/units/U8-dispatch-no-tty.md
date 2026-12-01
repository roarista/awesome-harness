# U8 dispatch-no-tty (branch: unit/U8-dispatch-no-tty)
CONTEXT: tools/dispatch-cloud.sh:64 launches Claude via `script -q /dev/null claude --cloud`; in background jobs stdin is a socket and `script` dies with "tcgetattr/ioctl: Operation not supported on socket" -> "no session id captured". Proven workaround (2026-11-30): python3 `pty.fork()` + execvp("claude",["claude","--cloud",prompt]), read the master fd up to 45s until `session_[A-Za-z0-9]+` appears, then kill the child.
REUSE: existing id grep, log line format, --dry-run in tools/dispatch-cloud.sh; tests/test_dispatch_cloud.sh harness.
CHANGE: tools/dispatch-cloud.sh only + tests/test_dispatch_cloud.sh. Replace the `script` + perl-alarm launch with an inline `python3 -c` pty launcher (stdlib only) that works with or without a TTY; keep the 30-45s cap and the session-id grep. Let the binary be overridable via env `DISPATCH_CLAUDE_BIN` (default `claude`) so tests can use a fake. --dry-run prints the python launcher command. Test: fake claude script that prints "session_TEST123" -> dispatch (non-dry, stdin </dev/null, in a temp repo with pushed spec) prints a log line containing session_TEST123; fake that prints nothing -> exit 1. Script stays <=100 lines.
OUT-OF-SCOPE: Codex path, hooks, settings, any real launch.
GOAL: tools/dispatch-cloud.sh launches Claude cloud sessions from background jobs with no TTY.
VERIFY:
```bash
bash -n tools/dispatch-cloud.sh
bash tests/test_dispatch_cloud.sh </dev/null
test $(wc -l < tools/dispatch-cloud.sh) -le 100
```
