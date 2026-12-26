#!/usr/bin/env bash
# dk-session-start-orient.sh — re-orient a session whose context window is empty.
#
# dk's session-boundary protocol IS a `/clear` protocol: `/dk:run` writes `.dk-state`, tells the
# operator to `/clear`, and resumes on the far side (RUNBOOK.md, "Session boundary"). SessionStart
# is the only event that fires on `clear`, `compact`, `resume` AND `startup`, so this single hook
# lands on every dk boundary — and it lands at the one moment injecting context is cheap, because
# there is nothing in the window yet to compete with.
#
# Three jobs, one message: where the run is, what the vault could supply for the next step, and
# which artifacts still have no note.
#
# Every contract used here lives in ./CONTRACTS.md — the wiki queue format, the six note types,
# and the "Step → types needed" table. None of it is re-decided in this file.

. "$(dirname "$0")/lib/dk-common.sh"

dk_read_stdin
dk_guard

# A forked session is a copy that already carries the parent's full context. Orienting it repeats
# what it can already see, so `fork` is the one source that gets nothing at all — not defensive
# coding, a real case with a real answer.
case "$(dk_json source)" in
  fork) exit 0 ;;
esac

# --- contract lookups (CONTRACTS.md, verbatim — do not extend here) -------------------------

# dk_types_for_step <group:name> — the "Step → types needed" table. The default arm is the whole
# point of the table: most pipeline steps open no new line of reasoning, so they get no nudge.
# A blanket "check the vault" on every session is exactly the pollution this design avoids.
dk_types_for_step() {
  case "$1" in
    arch:design|arch:gate)                                            printf '1 3' ;;
    plan:write|plan:review|plan:gate)                                 printf '1 3' ;;
    debug:run)                                                        printf '2 3' ;;
    discover:phase)                                                   printf '4' ;;
    requirements:specify|requirements:market)                         printf '4 5' ;;
    review:cycle|review:once)                                         printf '6' ;;
    close:milestone)                                                  printf '1 2 3 4 5 6' ;;
    *)                                                                return 0 ;;
  esac
}

# --- section a: the state head ---------------------------------------------------------------

STAGE="$(dk_state stage)"
MILESTONE="$(dk_state milestone)"
PHASE="$(dk_state phase)"
ROUND="$(dk_state round)"
VERDICT="$(dk_state verdict)"
NEXT="$(dk_state next)"

HEAD=""
DESC=""
[ -n "$MILESTONE" ] && DESC="milestone $MILESTONE"
[ -n "$PHASE" ]     && DESC="${DESC:+$DESC, }phase $PHASE"
[ -n "$STAGE" ]     && DESC="${DESC:+$DESC, }stage $STAGE"
[ -n "$ROUND" ]     && DESC="${DESC:+$DESC, }round $ROUND"

if [ -n "$DESC" ] || [ -n "$VERDICT" ] || [ -n "$NEXT" ]; then
  HEAD="dk run active"
  [ -n "$DESC" ]    && HEAD="$HEAD — $DESC"
  [ -n "$VERDICT" ] && HEAD="$HEAD (last verdict: $VERDICT)"
  HEAD="$HEAD."
  # `next:` is a POINTER by contract (references/state-contract.md), not a payload: the deciding
  # already happened when the line was written. Reproduce it verbatim — paraphrasing it, or
  # expanding the journal file it names, is how a resume ends up in the wrong place.
  [ -n "$NEXT" ] && HEAD="$HEAD Next: $NEXT"
fi

# --- sections b and c: both live behind the wiki kill switch ---------------------------------

NUDGE=""
BACKSTOP=""

if ! dk_flag_off wiki; then

  # b. Scoped query nudge, driven off the command name in `next:` — e.g. "/dk:plan:gate 03"
  # yields plan:gate. A two-segment command (`/dk:run`) or a missing `next:` matches nothing,
  # which is the correct outcome, not a gap.
  STEP="$(printf '%s' "$NEXT" | grep -oE '/dk:[A-Za-z0-9_-]+:[A-Za-z0-9_-]+' | head -1 | sed 's|^/dk:||')"
  TYPES=""
  [ -n "$STEP" ] && TYPES="$(dk_types_for_step "$STEP")"

  # A step that could use the vault, and a vault with something in it, are two conditions and
  # both are required: naming note types to a project that has no notes spends the operator's
  # first turn on a query that returns nothing.
  if [ -n "$TYPES" ] && [ -n "$(dk_vault)" ]; then
    NAMES=""
    for t in $TYPES; do
      NAMES="${NAMES:+$NAMES, }\"$(dk_type_name "$t")\""
    done

    SCOPE=""
    [ -n "$MILESTONE" ] && SCOPE="milestone $MILESTONE"
    [ -n "$PHASE" ]     && SCOPE="${SCOPE:+$SCOPE / }phase $PHASE"
    [ -z "$SCOPE" ]     && SCOPE="the current milestone"

    # Point at the vault, never query it: there is no user prompt yet, so a query run from here
    # would be unscoped. The model decides once the operator's first message arrives.
    NUDGE="Vault: the next step ($STEP) is one the wiki can inform. Relevant note types: $NAMES.
If the operator's first message takes up that work, use the \`dev-kit-core:vault-query\` skill,
scoped to those note types and to $SCOPE, plus \`project\` scope. If the conversation goes elsewhere, skip it."
  fi

  # c. Queue backstop, for artifacts whose note was not written when dk-stop-wiki-drain.sh asked.
  # They are recorded as asked, so the drain does not ask again in this session.
  PENDING="$(dk_pending)"
  if [ -n "$PENDING" ]; then
    MARKER="$(dk_marker wiki-asked)"
    [ -n "$MARKER" ] && printf '%s\n' "$PENDING" >> "$MARKER" 2>/dev/null
    BACKSTOP="Unsaved to the vault: $(printf '%s\n' "$PENDING" | wc -l | tr -d ' ') artifact(s) from earlier work have no up-to-date note.
$(printf '%s\n' "$PENDING" | dk_describe_pending)

Use the \`dev-kit-core:vault-save\` skill for these. Record reasoning only where the artifact or a
summary in this conversation supports it, and say in the note where it is no longer known."
  fi
fi

# --- emit ------------------------------------------------------------------------------------
# One message, up to three sections. Invariant 4: if every section is empty, dk_emit says nothing.

MSG="$HEAD"
[ -n "$NUDGE" ]    && MSG="${MSG:+$MSG

}$NUDGE"
[ -n "$BACKSTOP" ] && MSG="${MSG:+$MSG

}$BACKSTOP"

dk_emit SessionStart "$MSG"
