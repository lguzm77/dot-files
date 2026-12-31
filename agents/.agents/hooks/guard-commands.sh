#!/usr/bin/env bash
# PreToolUse guard shared by Claude Code and Codex.
#
# AGENTS.md asks agents to get approval before destructive git and shell
# commands. Prose is followed most of the time; this hook makes it every time.
# It reads the hook payload (JSON) on stdin and inspects the shell command.
#
#   exit 0  allow the tool call
#   exit 2  block it; stderr is shown to the agent as the reason
#
# Anything it cannot parse is allowed: a broken guard must not wedge a session.
set -euo pipefail
set -f # word splitting below must not expand globs such as *

payload=$(cat)

command -v jq >/dev/null 2>&1 || exit 0

# Codex may send an argv array such as ["bash", "-lc", "<script>"]; check the
# script itself rather than the wrapper.
cmd=$(printf '%s' "$payload" | jq -r '
  .tool_input.command // empty
  | if type != "array" then .
    elif length >= 3 and (.[-2] | test("^-l?c$")) then .[-1]
    else join(" ") end
' 2>/dev/null) || exit 0
[[ -n "$cmd" ]] || exit 0

cwd=$(printf '%s' "$payload" | jq -r '.cwd // empty' 2>/dev/null) || cwd=""

block() {
  printf 'Blocked by guard-commands: %s.\n' "$1" >&2
  printf 'Ask the user to approve or run it themselves; do not reword the command to get past this guard.\n' >&2
  exit 2
}

# A command that creates or switches branches first is not committing on main.
switches_branch=0
case "$cmd" in
  *"checkout -b"* | *"checkout -B"* | *"switch -c"* | *"switch --create"*)
    switches_branch=1
    ;;
esac

# Split chained commands so each one is checked from its first word.
segments=$(printf '%s\n' "$cmd" | awk '{ gsub(/&&|\|\||;|\|/, "\n"); print }')

git_re='^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*(sudo[[:space:]]+)?git[[:space:]]'
rm_re='^[[:space:]]*(sudo[[:space:]]+)?rm[[:space:]]'

while IFS= read -r seg; do
  # Pad with spaces so flags can be matched as whole words.
  s=" $(printf '%s' "$seg" | tr '\t' ' ') "

  if [[ "$seg" =~ $git_re ]]; then
    case "$s" in
      *" push "*)
        case "$s" in
          *" --force"* | *" -f "*) block "force push" ;;
          *" --delete "*) block "remote branch deletion" ;;
        esac
        ;;
      *" reset "*)
        case "$s" in *" --hard"*) block "git reset --hard" ;; esac
        ;;
      *" branch "*)
        case "$s" in
          *" -d "* | *" -D "* | *" --delete "*) block "branch deletion" ;;
        esac
        ;;
      *" add "*)
        case "$s" in
          *" -A "* | *" --all "*) block "git add -A (stage named paths instead)" ;;
        esac
        ;;
      *" commit "*)
        if [[ "$switches_branch" -eq 0 ]]; then
          branch=$(git -C "${cwd:-.}" symbolic-ref --short -q HEAD 2>/dev/null) || branch=""
          if [[ "$branch" == "main" || "$branch" == "master" ]]; then
            block "commit directly on $branch (create a branch first)"
          fi
        fi
        ;;
    esac
  fi

  if [[ "$seg" =~ $rm_re ]]; then
    recursive=0
    force=0
    for word in $s; do
      case "$word" in
        --recursive) recursive=1 ;;
        --force) force=1 ;;
        --*) ;;
        -*)
          case "$word" in *[rR]*) recursive=1 ;; esac
          case "$word" in *f*) force=1 ;; esac
          ;;
      esac
    done
    if [[ "$recursive" -eq 1 && "$force" -eq 1 ]]; then
      block "rm -rf"
    fi
  fi
done <<EOF
$segments
EOF

exit 0
