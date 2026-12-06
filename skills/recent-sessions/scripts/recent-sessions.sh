#!/bin/bash
# List the most recent Claude Code sessions, grouped by repository, each with
# the command that resumes it. `claude --resume` only finds a session from the
# folder it was started in, so the command changes to that folder first.
#
# Usage: recent-sessions.sh [count] [filter]
#   count   how many sessions to list (default 10)
#   filter  only sessions whose folder, branch or title contains this text,
#           ignoring case
#
# Needs bash 3.2 or later, jq and git, and works with BSD and GNU tools.

set -u
shopt -s nullglob nocasematch

count=10
filter=""
for arg in "$@"; do
  case "$arg" in
    -h|--help) sed -n '2,11s/^# \{0,1\}//p' "$0"; exit 0 ;;
    ''|*[!0-9]*) filter="${filter:+$filter }$arg" ;;
    *) count=$arg ;;
  esac
done

projects="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects"
# The session running this script, when there is one: it's the newest file
# and never the one being looked for.
current=${CLAUDE_CODE_SESSION_ID:-}

# Every session file with its modification time, newest first. Session files
# sit directly in each project folder; subagent transcripts are a level deeper
# and are left out.
if stat -c %Y / >/dev/null 2>&1; then
  by_age() { stat -c '%Y %n' "$@"; }
else
  by_age() { stat -f '%m %N' "$@"; }
fi
sessions=("$projects"/*/*.jsonl)
if [ "${#sessions[@]}" -eq 0 ]; then
  echo "No sessions found in $projects."
  exit 0
fi

# Each transcript is boiled down to a few short fields, read with grep because
# a transcript can run to tens of megabytes:
#   cwd, entrypoint      where and how the session started, from the first
#                        record that has them
#   gitBranch            the branch it was on most recently
#   "type":"assistant"   present once Claude has replied
#   customTitle, aiTitle, lastPrompt
#                        the title the session picker shows: a name given with
#                        /rename, otherwise the generated title, or failing
#                        those the last prompt
# Claude Code re-appends the title records every few turns, so the latest of
# these are all in the last part of the file. Reading only the last megabyte
# keeps a long session as quick to list as a short one; a cut-off record at
# its start can't match, because each pattern starts with its key.
head_fields='"(cwd|entrypoint)":"[^"]*"'
tail_fields='"gitBranch":"[^"]*"|"type":"assistant"|"(customTitle|aiTitle|lastPrompt)":"([^"\\]|\\.)*"'
tail_bytes=1000000

# fields <file> [all]: the fields above, one `"key":"value"` per line, reading
# the whole file rather than its end when asked for all.
fields() {
  grep -m1 -o -E "$head_fields" "$1"
  if [ "${2:-}" = all ]; then
    grep -o -E "$tail_fields" "$1"
  else
    tail -c "$tail_bytes" "$1" | grep -o -E "$tail_fields"
  fi
}

# The fields as one row: folder, branch, title and entrypoint, or nothing for a
# session closed before Claude replied. The first cwd and entrypoint are kept,
# and the last of everything else.
summary_jq='
  reduce (inputs | "{" + . + "}" | fromjson? // empty) as $o ({};
    ($o | keys[0]) as $k
    | if $k == "type" then .replied = true
      elif ($k == "cwd" or $k == "entrypoint") and has($k) then .
      else . + $o
      end)
  | select(.replied and .cwd)
  | [ .cwd,
      (.gitBranch // ""),
      ((.customTitle // .aiTitle // .lastPrompt // "")
        | gsub("[\\t\\n\\r ]+"; " ") | ltrimstr(" ")
        | if length > 72 then .[0:71] + "…" else . end),
      (.entrypoint // "") ]
  | join("\u001f")'

rows=""
n=0
while read -r mtime f; do
  [ "$n" -ge "$count" ] && break
  sid=${f##*/}
  sid=${sid%.jsonl}
  [ "$sid" = "$current" ] && continue

  summary=$(fields "$f" | jq -nrR "$summary_jq" 2>/dev/null)
  # Split on the unit separator, not a tab: bash merges runs of tabs, which
  # would shift the fields after an empty branch.
  IFS=$'\x1f' read -r cwd branch title app <<<"$summary"
  # No reply or no title in the last megabyte (one huge record, say): read the
  # whole file.
  if [ -z "$title" ] && [ "$(wc -c < "$f")" -gt "$tail_bytes" ]; then
    summary=$(fields "$f" all | jq -nrR "$summary_jq" 2>/dev/null)
    IFS=$'\x1f' read -r cwd branch title app <<<"$summary"
  fi
  [ -n "$summary" ] || continue

  if [ -n "$filter" ] && [[ "$cwd $branch $title" != *"$filter"* ]]; then
    continue
  fi
  rows="${rows}${mtime}	${cwd}	${branch}	${title}	${sid}	${app}
"
  n=$((n + 1))
done < <(by_age "${sessions[@]}" 2>/dev/null | sort -rn)

if [ -z "$rows" ]; then
  if [ -n "$filter" ]; then echo "No recent sessions match \"$filter\"."; else echo "No sessions found in $projects."; fi
  exit 0
fi

# The repository each folder belongs to, so sessions started in a subfolder or
# a linked worktree are listed under their main checkout. A folder that isn't
# in a git repo, or no longer exists, stands for itself.
roots=""
while IFS= read -r cwd; do
  root=$cwd
  if [ ! -d "$cwd" ]; then
    kind=gone
  elif common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null); then
    kind=repo
    case "$common" in
      */.git) root=${common%/.git} ;;
      *) root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null) || root=$cwd ;;
    esac
  else
    kind=folder
  fi
  roots="${roots}${cwd}	${kind}	${root}
"
done < <(printf '%s' "$rows" | cut -f2 | sort -u)

colour=0
[ -t 1 ] && colour=1

# Group the sessions by repository, the most recently used first.
awk -F'\t' -v home="$HOME" -v now="$(date +%s)" -v colour="$colour" '
  function c(code, s) { return colour ? "\033[" code "m" s "\033[0m" : s }
  function tilde(p) {
    if (p == home) return "~"
    if (index(p, home "/") == 1) return "~" substr(p, length(home) + 1)
    return p
  }
  # A folder as the shell should be given it: ~-shortened when it has no
  # characters that need quoting, otherwise in single quotes.
  function shell_path(p) {
    if (p ~ /^[A-Za-z0-9._\/+-]+$/) return tilde(p)
    gsub(/\047/, "\047\\\047\047", p)
    return "\047" p "\047"
  }
  function ago(t,    s) {
    s = now - t
    if (s < 120) return "just now"
    if (s < 3600) return int(s / 60) "m ago"
    if (s < 86400) return int(s / 3600) "h ago"
    if (s < 1209600) return int(s / 86400) "d ago"
    return int(s / 604800) "w ago"
  }
  NR == FNR { kind[$1] = $2; root[$1] = $3; next }
  {
    repo = root[$2]
    if (!(repo in count)) order[++groups] = repo
    count[repo]++
    line = "  " c("2", ago($1))
    # Claude Code records the branch as HEAD outside a git repo.
    if ($3 != "" && kind[$2] != "folder") line = line " · " c("35", $3)
    line = line " · " ($4 != "" ? $4 : "(untitled)")
    if ($6 == "claude-desktop") line = line c("2", " · desktop")
    else if ($6 != "" && $6 != "cli") line = line c("2", " · " $6)
    line = line "\n" c("2", kind[$2] == "gone" ? "    folder no longer exists: " tilde($2) \
                                 : "    cd " shell_path($2) " && claude -r " $5)
    lines[repo] = lines[repo] line "\n"
  }
  END {
    for (g = 1; g <= groups; g++) {
      if (g > 1) print ""
      printf "%s\n%s", c("1;36", tilde(order[g])), lines[order[g]]
    }
  }' <(printf '%s' "$roots") <(printf '%s' "$rows")
