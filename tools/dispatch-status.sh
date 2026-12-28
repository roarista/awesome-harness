#!/usr/bin/env bash
# dispatch-status.sh — dispatch-cloud.sh --status: one line per dispatched unit branch
# (latest dispatch in 48h), read from the cloud-dispatch.log of EVERY worktree of this repo.
#   QUESTION <branch> <sha> <q> | BLOCKED <branch> <sha> <reason> | PUSHED <branch> <sha>
#   SILENT <branch> <min>: pushed, not READY, no push >20 min (re-dispatch --force)
#   STALLED <branch> <min>: never pushed, >30 min | WAITING <branch> <min>
#   STRANDED <branch> <old-branch>: spec changed mid-run, builder stopped on -old- (re-dispatch --force)
# A branch already merged into origin/main is not listed. Run from any checkout of the repo.
set -euo pipefail
board=0
marker_pattern="^(READY(-TO-MERGE)?|QUESTION|BLOCKED|DONE)([[:space:]:]|$)"
[[ "${1:-1}" == 2 ]] && board=1
spec_branch() { head -n 1 "$1" | sed -n 's/.*(branch: \([^),;[:space:]]*\).*/\1/p'; }  # first token only
age_s() { python3 -c 'import sys,time,calendar as c; print(int(time.time())-c.timegm(time.strptime(sys.argv[1],"%Y-%m-%dT%H:%M:%SZ")))' "$1" 2>/dev/null; }
# Every worktree keeps its own log (Ro 12-13: 176 worktrees, --status saw none), so read them all.
logs="$( { echo "$PWD"; git worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p'; } | sort -u |
  while read -r wt; do if [[ -f "$wt/.artifacts/cloud-dispatch.log" ]]; then
    awk -v wt="$wt" 'NF>=4 {print $2 "\t" wt "\t" $0}' "$wt/.artifacts/cloud-dispatch.log"; fi; done | sort -t$'\t' -k1,1 | cut -f2-)"
[[ -n "$logs" || "$board" -eq 1 ]] || exit 0
remote="$(git ls-remote origin 'refs/heads/*')" || { echo "git ls-remote origin failed" >&2; exit 1; }
now="$(date +%s)"
# a branch already in main is landed: not listed (stale origin/main only lists more, never hides)
git fetch -q origin main 2>/dev/null || echo "warning: git fetch origin main failed; landed check uses the local origin/main" >&2
# Seed the board from remote refs, including worker branches dispatched elsewhere.
# Log entries follow the seeds so the latest dispatch still wins.
if [[ "$board" -eq 1 ]]; then
  seeds="$(printf '%s\n' "$remote" | awk '$2 ~ /^refs\/heads\/unit\// {print "-\t-\t" substr($2,12)}')"
  logs="$(printf '%s\n%s' "$seeds" "$logs")"
fi
while IFS=$'\t' read -r wt entry seed; do
  marker="-"
  if [[ -n "$seed" ]]; then
    br="$seed"
    min=0
    shown_age=-
  else
    read -r _ ts _id spec _rest <<< "$entry"
    age="$(age_s "$ts")" || continue
    [[ "$spec" == /* ]] || spec="$wt/$spec"
    [[ -n "$age" && "$age" -le 172800 && -f "$spec" ]] || continue
    br="$(spec_branch "$spec")"; [[ -n "$br" ]] || continue
    min=$((age / 60))
    shown_age="${min}m"
  fi
  rsha="$(printf '%s\n' "$remote" | awk -v r="refs/heads/$br" '$2==r {print $1}')"
  if [[ -n "$rsha" ]]; then
    state="PUSHED $br $rsha"
    if git cat-file -e "$rsha" 2>/dev/null || git fetch -q origin "refs/heads/$br" 2>/dev/null; then
      git merge-base --is-ancestor "$rsha" origin/main 2>/dev/null && continue
      message="$(git log -1 --format=%B "$rsha" 2>/dev/null || true)"
      quiet=$(( (now - $(git log -1 --format=%ct "$rsha" 2>/dev/null || echo "$now")) / 60 ))
      if [[ "$board" -eq 1 ]]; then
        ((quiet < 0)) && quiet=0
        if [[ -n "$seed" ]]; then min="$quiet"; fi
        shown_age="${quiet}m"
        marker="$(git log --first-parent -1 --format=%B --extended-regexp \
          --grep="$marker_pattern" "$rsha" --not origin/main 2>/dev/null |
          awk -v pattern="$marker_pattern" '$0 ~ pattern {print; exit}' || true)"
        [[ -n "$marker" ]] || marker="-"
      fi
      [[ "$quiet" -gt "$min" ]] && quiet="$min"  # an old sha from before this dispatch counts from the dispatch
      state="$(printf '%s\n' "$message" | awk -v br="$br" -v sha="$rsha" -v quiet="$quiet" '
        /^QUESTION:/ { sub(/^QUESTION:[[:blank:]]*/, ""); print "QUESTION", br, sha, $0; found=1; exit }
        /^READY/ { ready=1 }
        /^BLOCKED:/ && !blocked { sub(/^BLOCKED:[[:blank:]]*/, ""); reason=$0; blocked=1 }
        END {
          if (!found && blocked) print "BLOCKED", br, sha, reason
          if (!found && !blocked && !ready && quiet > 20) print "SILENT", br, quiet
          else if (!found && !blocked) print "PUSHED", br, sha
        }')"
      if [[ "$board" -eq 1 ]]; then
        current="$(printf '%s\n' "$message" | awk -v pattern="$marker_pattern" '$0 ~ pattern {print; exit}')"
        if [[ -n "$current" ]]; then
          state="${current%%[ :]*} $br"
        fi
      fi
      # spec changed mid-run: the builder pushed to <br>-old-<sha> after this dispatch and stopped
      [[ -z "$seed" && ( "$state" == PUSHED* || "$state" == SILENT* ) ]] && while read -r osha obr; do  # never hides QUESTION/BLOCKED
        [[ -n "$osha" ]] && { git cat-file -e "$osha" 2>/dev/null || git fetch -q origin "refs/heads/$obr" 2>/dev/null; } || continue
        oct="$(git log -1 --format=%ct "$osha" 2>/dev/null)" || continue
        if [[ "$oct" -gt $((now - age)) && "$oct" -gt "$(git log -1 --format=%ct "$rsha")" ]]; then
          state="STRANDED $br $obr (merge main into $br, cherry-pick, dispatch --force)"; fi
      done < <(printf '%s\n' "$remote" | awk -v p="refs/heads/$br-old-" 'index($2,p)==1 {print $1, substr($2,12)}')
    fi
  elif [[ "$min" -gt 30 ]]; then state="STALLED $br $min"
  else state="WAITING $br $min"; fi
  if [[ "$board" -eq 1 ]]; then
    printf '%s %s %s %s\n' "${state%% *}" "$br" "$shown_age" "$marker"
  else
    printf '%s\n' "$state"
  fi
done <<< "$logs" | awk '{ line[NR]=$0; branch[NR]=$2; latest[$2]=NR }
  END { for (i=1; i<=NR; i++) if (latest[branch[i]]==i) print line[i] }'
