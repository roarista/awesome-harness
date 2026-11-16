#!/bin/bash
# Read-only disk report. Python's stdlib supplies timeouts on macOS too.
set -u
set -o pipefail

bounded() {
    python3 - "$@" <<'PY'
import errno
import os
import pty
import selectors
import signal
import subprocess
import termios
import time
import sys

seconds, *command = sys.argv[1:]
try:
    if command[0] == "--stream":
        command = command[1:]
        reader, writer = pty.openpty()
        settings = termios.tcgetattr(writer)
        settings[1] &= ~termios.OPOST
        termios.tcsetattr(writer, termios.TCSANOW, settings)
        child = None
        try:
            child = subprocess.Popen(command, stdout=writer)
            os.close(writer)
            writer = None
            deadline = time.monotonic() + float(seconds)
            with selectors.DefaultSelector() as selector:
                selector.register(reader, selectors.EVENT_READ)
                while True:
                    remaining = deadline - time.monotonic()
                    if remaining <= 0 or not selector.select(remaining):
                        raise subprocess.TimeoutExpired(command, seconds)
                    try:
                        chunk = os.read(reader, 65536)
                    except OSError as error:
                        if error.errno != errno.EIO:
                            raise
                        break
                    if not chunk:
                        break
                    sys.stdout.buffer.write(chunk)
                    sys.stdout.buffer.flush()
            sys.exit(child.wait(timeout=max(0, deadline - time.monotonic())))
        finally:
            os.close(reader)
            if writer is not None:
                os.close(writer)
            if child is not None:
                if child.poll() is None:
                    child.send_signal(signal.SIGKILL)
                child.wait()
    result = subprocess.run(command, timeout=float(seconds))
    sys.exit(result.returncode if result.returncode >= 0 else 1)
except subprocess.TimeoutExpired:
    print(f"{command[0]}: timed out after {seconds}s", file=sys.stderr)
    sys.exit(124)
except OSError as error:
    print(f"{command[0]}: {error}", file=sys.stderr)
    sys.exit(1)
PY
}

if ! command -v python3 >/dev/null 2>&1; then
    printf '%s\n' 'python3 (stdlib) is required for bounded execution.' >&2
    exit 1
fi
if [[ -z ${HOME:-} || ! -d $HOME ]]; then
    printf '%s\n' 'HOME must name an existing directory.' >&2
    exit 1
fi

printf '%s\n' '=== Root filesystem ==='
bounded 3 df -h / | head -n 5

printf '\n%s\n' '=== Largest directories under HOME (depth 2; top 15) ==='
bounded 20 --stream du -xhd2 "$HOME" 2>/dev/null | sort -hr | head -n 15

printf '\n%s\n' '=== Docker disk usage ==='
if command -v docker >/dev/null 2>&1; then
    if ! bounded 10 docker system df 2>/dev/null | head -n 10; then
        printf '%s\n' 'docker: not running'
    fi
else
    printf '%s\n' 'docker: not running'
fi

printf '\n%s\n' '=== Files >1GB modified in the last 7 days (up to 20) ==='
bounded 15 --stream find "$HOME" -type f -size +1G -mtime -7 -print 2>/dev/null | head -n 20

printf '\n%s\n' '=== Agent processes by RSS (KiB; top 10) ==='
printf '%s\n' 'PID RSS ELAPSED COMMAND'
bounded 3 ps -axo pid,rss,etime,command |
    awk 'NR > 1 { command = $0; sub(/^[[:space:]]*[0-9]+[[:space:]]+[0-9]+[[:space:]]+[^[:space:]]+[[:space:]]+/, "", command); if (command ~ /claude|codex|node|python|opencode|gemini/) print }' |
    sort -k2,2nr | head -n 10

printf '\n%s\n' 'Read-only. To free space, name what to delete; nothing was removed.'
