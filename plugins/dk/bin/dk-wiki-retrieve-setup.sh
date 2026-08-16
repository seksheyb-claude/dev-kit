#!/usr/bin/env bash
# dk-wiki-retrieve-setup.sh — provision claude-obsidian's chunk-level retrieval for this project.
#
# Turns the vault from page-level (`claude-obsidian:wiki-query` reads whole notes) into
# chunk-level (BM25 over ~500-token contextualised chunks). Once this has run, the two read-path
# hooks feature-detect it and start naming `retrieve.py` instead of the skill — see
# ../hooks/CONTRACTS.md, "The read path".
#
# WHY the sidecar layout, in one line each — the long form is in CONTRACTS.md:
#   1. claude-obsidian's scripts derive their vault from their own location and take no --vault
#      flag, so they must live inside the vault they serve.
#   2. Vault root must contain wiki/ — which is the repo root — so copying them there would
#      collide with the project's own scripts/.
#   3. collect_pages() drops any page whose ABSOLUTE path has a dotted part, so a sidecar under
#      .claude/ indexes zero pages, silently, exit 0.
# docs/state/wiki-tools/ is the one location that satisfies all three, and it sits with
# docs/state/graphs/ where the other derived, regenerable, gitignored index already lives.
#
# Fully on-machine. Stage 1 always runs --no-llm (tier-3 synthetic prefixes): the other two tiers
# send page bodies off-machine and prompt for consent, which cannot be answered from a pipeline
# step. An operator who wants tier 1/2 runs the vendor's own bin/setup-retrieve.sh by hand.
#
# Idempotent. Safe to re-run after new notes land or after a claude-obsidian update.
#
# Usage:
#   dk-wiki-retrieve-setup.sh [--root <repo>] [--from <claude-obsidian-dir>] [--check] [--rebuild]

set -uo pipefail

ROOT="$PWD"
FROM=""
CHECK=false
REBUILD=false

while [ $# -gt 0 ]; do
  case "$1" in
    --root)    ROOT="${2:-}"; shift ;;
    --from)    FROM="${2:-}"; shift ;;
    --check)   CHECK=true ;;
    --rebuild) REBUILD=true ;;
    -h|--help) sed -n '2,26p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) printf 'ERR: unknown flag: %s\n' "$1" >&2; exit 2 ;;
  esac
  shift
done

say()  { printf '%s\n' "$@"; }
warn() { printf 'WARN: %s\n' "$@" >&2; }
die()  { printf 'FAIL: %s\n' "$1" >&2; exit "${2:-1}"; }

TOOLS="$ROOT/docs/state/wiki-tools"

# --- 1. the vault must exist and hold something ----------------------------------------------
# Same test as dk_vault in ../hooks/lib/dk-common.sh: a directory with no notes is not a vault
# worth indexing, and provisioning one produces an empty index that reads as a working one.
[ -d "$ROOT/wiki" ] || die "no vault at $ROOT/wiki — run claude-obsidian's bin/setup-vault.sh first" 3
find "$ROOT/wiki" -name '*.md' -type f -print -quit 2>/dev/null | grep -q . \
  || die "vault at $ROOT/wiki holds no notes yet — nothing to index" 3

# --- 2. locate claude-obsidian's retrieval scripts ---------------------------------------------
# The plugin install directory is replaced on every update, so this resolves at run time and the
# copy below is refreshed by re-running. Never symlink into the cache: CONTRACTS.md makes the
# same point about the statusline, and a dangling symlink here fails silently at query time.
if [ -z "$FROM" ]; then
  FROM="$(find "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/plugins" \
            -maxdepth 5 -type f -path '*claude-obsidian*/scripts/retrieve.py' 2>/dev/null |
          sort -V | tail -1)"
  [ -n "$FROM" ] && FROM="$(cd "$(dirname "$FROM")/.." && pwd)"
fi
[ -n "$FROM" ] && [ -d "$FROM/scripts" ] \
  || die "could not find claude-obsidian's scripts/ — pass --from <plugin-dir>" 4

for f in contextual-prefix.py bm25-index.py rerank.py retrieve.py; do
  [ -f "$FROM/scripts/$f" ] || die "claude-obsidian at $FROM is missing scripts/$f" 4
done

# --- 3. --check is read-only and reports, it does not provision --------------------------------
if $CHECK; then
  say "vault:   $ROOT/wiki ($(find "$ROOT/wiki" -name '*.md' -type f | wc -l | tr -d ' ') notes)"
  say "source:  $FROM"
  say "tools:   $TOOLS $([ -d "$TOOLS" ] && echo '(present)' || echo '(absent)')"
  if [ -s "$TOOLS/.vault-meta/bm25/index.json" ]; then
    say "status:  provisioned — the read-path hooks will name retrieve.py"
  else
    say "status:  NOT provisioned — the read-path hooks will name claude-obsidian:wiki-query"
  fi
  exit 0
fi

# --- 4. provision -------------------------------------------------------------------------------
mkdir -p "$TOOLS" || die "could not create $TOOLS"

# Refresh the scripts every run: a stale copy against a newer chunk schema is the failure mode
# that looks like a working index and returns wrong hits.
rm -rf "$TOOLS/scripts"
cp -R "$FROM/scripts" "$TOOLS/scripts" || die "could not copy scripts from $FROM"
chmod +x "$TOOLS"/scripts/*.py 2>/dev/null

# The symlink is what makes VAULT_ROOT/wiki resolve to the real pages without moving them. The
# pages keep exactly one home; this is a second name for it, not a second copy.
[ -L "$TOOLS/wiki" ] && rm -f "$TOOLS/wiki"
[ -e "$TOOLS/wiki" ] && die "$TOOLS/wiki exists and is not a symlink — refusing to replace it" 5
ln -s ../../../wiki "$TOOLS/wiki" || die "could not link the vault into $TOOLS"
[ -d "$TOOLS/wiki" ] || die "the vault symlink does not resolve — expected $ROOT/wiki" 5

# Everything under here is derived from the notes and rebuilt by re-running this script, so none
# of it is committed: not the vendored scripts, not the symlink, and not the chunk index (which
# is one JSON file per chunk and would swamp every diff the vault appears in).
#
GI_FILE="$ROOT/.gitignore"
#
# Write only when .gitignore says NOTHING about this path. Three states, and only the third is
# ours to act on:
#
#   1. already ignored — by this rule or a broader one like `docs/state/`. Nothing to do, and
#      asking git rather than grepping for a literal line is what makes this safe to keep once
#      bootstrap:init's scaffold carries the rule too: no duplicate, whatever phrasing init used.
#   2. mentioned but not ignored — the operator has deliberately un-ignored it, which is done by
#      negation (`!docs/state/wiki-tools/`). git reports a trailing negation as `::`, i.e.
#      indistinguishable from never-mentioned, so check-ignore ALONE cannot see this case and an
#      earlier version of this script re-added the rule and silently overrode the operator.
#      A textual mention is the only signal there is; treat any of it as an opinion and leave.
#   3. unmentioned — append.
if git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  if git -C "$ROOT" check-ignore -q 'docs/state/wiki-tools/' 2>/dev/null; then
    :
  elif grep -q 'wiki-tools' "$GI_FILE" 2>/dev/null; then
    say "Note: .gitignore mentions wiki-tools but does not ignore it — leaving it alone."
    say "      The chunk index will be committed. Remove the negation to restore the default."
  else
    printf '\n# dk: derived wiki retrieval index — rebuild with dk-wiki-retrieve-setup.sh\ndocs/state/wiki-tools/\n' \
      >> "$GI_FILE"
    say "gitignored docs/state/wiki-tools/"
  fi
fi

# --- 5. build ------------------------------------------------------------------------------------
PREFIX_ARGS=(--all --no-llm)
$REBUILD && PREFIX_ARGS+=(--rebuild)

say "═══ stage 1: chunk + contextualise (tier 3, on-machine) ═══"
python3 "$TOOLS/scripts/contextual-prefix.py" "${PREFIX_ARGS[@]}" || die "stage 1 failed" 6

say "═══ stage 2: BM25 index ═══"
python3 "$TOOLS/scripts/bm25-index.py" build || die "stage 2 failed" 6

[ -s "$TOOLS/.vault-meta/bm25/index.json" ] \
  || die "stage 2 reported success but wrote no index — treat the vault as unprovisioned" 6

say ""
say "Provisioned. The read-path hooks will now name retrieve.py."
# Reranking is a bonus, not a requirement — retrieve.py falls back to bm25-only. Say so rather
# than failing, or a machine without ollama looks broken when it is merely running one stage.
command -v ollama >/dev/null 2>&1 \
  || say "Note: ollama is not installed, so queries run BM25-only. Pass --no-rerank to silence the notice."
