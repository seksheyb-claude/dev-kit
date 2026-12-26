#!/usr/bin/env bash
# dk-stop-wiki-drain.sh — registered on Stop and PreCompact: the REASONING-CAPTURE end of the
# wiki queue. Both fire while the deliberation behind a new artifact is still in context, which is
# the only time "why did the other option lose" can be answered.
#
#   Stop        asks for a note. The text continues the conversation, so Claude acts on it at once;
#               each artifact change is therefore asked for once per session.
#   PreCompact  cannot ask for anything: Claude Code takes its stdout as instructions for the
#               compaction summary. So it asks the summary to keep the reasoning, as plain text, and
#               dk-session-start-orient.sh asks for the notes right after the compaction.
#
# Neither path clears the queue. dk-vault.mjs does, once the note exists and passes its check.
#
# Contracts: ../CONTRACTS.md — "The wiki queue", "Note frontmatter".

. "$(dirname "$0")/lib/dk-common.sh"

dk_read_stdin
dk_guard
dk_flag_off wiki && exit 0

[ -s "$(dk_queue)" ] || exit 0
PENDING="$(dk_pending)"
[ -n "$PENDING" ] || exit 0

if [ "$(dk_json hook_event_name)" = "PreCompact" ]; then
  printf '%s\n' "These artifacts have no vault note yet. Keep in the summary the reasoning behind each one:
the options considered and why each lost, the diagnosis behind a fix, the incident behind a constraint.

$(printf '%s\n' "$PENDING" | dk_describe_pending)"
  exit 0
fi

# Drop what this session was already asked for. An entry carries the time of its change, so a later
# edit to the same artifact is a new line and is asked for again. With nowhere to record the
# request, stay silent: repeating it would keep the conversation from ever stopping.
MARKER="$(dk_marker wiki-asked)"
[ -n "$MARKER" ] && : 2>/dev/null >> "$MARKER" || exit 0
NEW="$(printf '%s\n' "$PENDING" | grep -vxF -f "$MARKER")"
[ -n "$NEW" ] || exit 0
printf '%s\n' "$NEW" >> "$MARKER" 2>/dev/null || exit 0

dk_emit Stop "dk wiki: $(printf '%s\n' "$NEW" | wc -l | tr -d ' ') artifact(s) changed and have no up-to-date vault note.

$(printf '%s\n' "$NEW" | dk_describe_pending)

Use the \`dev-kit-core:vault-save\` skill now, while the reasoning behind them is in context. Copy
\`type\` and \`scope\` from the lines above."
exit 0
