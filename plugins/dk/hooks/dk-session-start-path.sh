#!/usr/bin/env bash
# SessionStart: put this plugin's scripts/ on PATH for the session's Bash commands, so they can be
# called as bare commands. Runs in every project, prints nothing and never blocks. The folder is not
# named bin/ because claude.ai does not install a plugin that has one.
#
# The folder goes after the existing PATH, so it cannot shadow a system command. dk and dev-kit-core
# ship identical copies, so that each works without the other.

[ -n "${CLAUDE_ENV_FILE:-}" ] || exit 0
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../scripts" 2>/dev/null && pwd)" || exit 0

# Single-quoted, so that spaces, $ and backticks in the path stay literal.
quoted="'$(printf '%s' "$dir" | sed "s/'/'\\\\''/g")'"
line="export PATH=\"\$PATH\":$quoted"

# Resume, clear and compact run this again.
grep -qxF -- "$line" "$CLAUDE_ENV_FILE" 2>/dev/null && exit 0
# Start on a new line if another hook left the file without one.
[ -n "$(tail -c 1 "$CLAUDE_ENV_FILE" 2>/dev/null)" ] && line=$'\n'"$line"
printf '%s\n' "$line" 2>/dev/null >> "$CLAUDE_ENV_FILE"
exit 0
