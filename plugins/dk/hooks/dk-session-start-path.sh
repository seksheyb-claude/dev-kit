#!/usr/bin/env bash
# SessionStart: put this plugin's scripts/ on PATH for the session's Bash commands, so they can be
# called as bare commands. Runs in every project, prints nothing and never blocks. The folder is not
# named bin/ because claude.ai does not install a plugin that has one.
#
# The folder goes after the existing PATH, so it cannot shadow a system command. dk and dev-kit-core
# ship identical copies, so that each works without the other.

[ -n "${CLAUDE_ENV_FILE:-}" ] || exit 0
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../scripts" 2>/dev/null && pwd)" || exit 0

name="$(sed -n 's/.*"name": *"\([a-z0-9-]*\)".*/\1/p' "$dir/../.claude-plugin/plugin.json" 2>/dev/null | head -1 | tr - _)"
var="DEVKIT_PATH_${name:-plugin}"

# Single-quoted, so that spaces, $ and backticks in the path stay literal.
quoted="'$(printf '%s' "$dir" | sed "s/'/'\\\\''/g")'"
# After a plugin update a resumed session still has the old version's line, so each line first takes
# out the folder that an earlier one added. Only appends: other hooks write to this file at the same time.
line="case \"\$PATH\" in *\":\${$var:-//none}\"*) PATH=\"\${PATH%%:\"\$$var\"*}\${PATH#*:\"\$$var\"}\";; esac; $var=$quoted; export PATH=\"\$PATH:\$$var\""

# Resume, clear and compact run this again.
[ "$(grep -F -- "; $var=" "$CLAUDE_ENV_FILE" 2>/dev/null | tail -n 1)" = "$line" ] && exit 0
# Start on a new line if another hook left the file without one.
[ -n "$(tail -c 1 "$CLAUDE_ENV_FILE" 2>/dev/null)" ] && line=$'\n'"$line"
printf '%s\n' "$line" 2>/dev/null >> "$CLAUDE_ENV_FILE"
exit 0
