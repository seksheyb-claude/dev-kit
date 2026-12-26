#!/usr/bin/env bash
# Test for dk-session-start-path.sh, and for dev-kit-core's identical copy. Exit 0 = all pass.

set -u
HOOKS="$(cd "$(dirname "$0")/.." && pwd)"
CORE="$(cd "$HOOKS/../../dev-kit-core" && pwd)"
HOOK="$HOOKS/dk-session-start-path.sh"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
FAILED=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 — expected [$2] got [$3]"; FAILED=1; fi; }

cmp -s "$HOOK" "$CORE/hooks/session-start-path.sh"; check "dev-kit-core ships an identical copy" 0 "$?"
cd "$W" || exit 2   # no .dk-state: the hook still has to run

OUT="$(env -u CLAUDE_ENV_FILE bash "$HOOK" </dev/null 2>&1)"; check "no CLAUDE_ENV_FILE: exit 0" 0 "$?"
check "no CLAUDE_ENV_FILE: silent" "" "$OUT"
OUT="$(CLAUDE_ENV_FILE="$W/no/such/dir/env" bash "$HOOK" </dev/null 2>&1)"; check "unwritable env file: exit 0" 0 "$?"
check "unwritable env file: silent" "" "$OUT"

# A plugin folder with every character that could break the quoting.
ODD="$W/a b's \$HOME \`id\` \"q\" & \\ (x)/dk"
mkdir -p "$ODD/hooks" "$ODD/scripts"; cp "$HOOK" "$ODD/hooks/"
printf '#!/bin/sh\necho found\n' > "$ODD/scripts/dk-probe"; chmod +x "$ODD/scripts/dk-probe"
export CLAUDE_ENV_FILE="$W/env"
printf 'export KEEP=1' > "$CLAUDE_ENV_FILE"   # another hook's line, with no newline
for source in startup resume clear compact; do
  OUT="$(printf '{"source":"%s"}' "$source" | bash "$ODD/hooks/dk-session-start-path.sh" 2>&1)"
  check "$source: exit 0 and silent" "0:" "$?:$OUT"
done
check "repeat runs add one line, after the existing one" 2 "$(grep -c . "$CLAUDE_ENV_FILE")"
check "the folder resolves after sourcing" found "$(bash -c '. "$1"; dk-probe' _ "$CLAUDE_ENV_FILE" 2>&1)"
check "the existing line survives" 1 "$(sh -c '. "$1"; echo "$KEEP"' _ "$CLAUDE_ENV_FILE")"
check "the folder goes last on PATH" "$ODD/scripts" "$(bash -c '. "$1"; printf %s "${PATH##*:}"' _ "$CLAUDE_ENV_FILE")"

# A resumed session after a plugin update: the new version must win, and nothing else may change.
for v in 1 2; do for p in dk dev-kit-core; do
  d="$W/v$v/$p"; mkdir -p "$d/hooks" "$d/scripts" "$d/.claude-plugin"; cp "$HOOK" "$d/hooks/"
  printf '{\n  "name": "%s"\n}\n' "$p" > "$d/.claude-plugin/plugin.json"
  printf '#!/bin/sh\necho %s\n' "$p$v" > "$d/scripts/probe-$p"; chmod +x "$d/scripts/probe-$p"
done; done
export CLAUDE_ENV_FILE="$W/env2"; : > "$CLAUDE_ENV_FILE"
for v in 1 1 2 2; do for p in dk dev-kit-core; do bash "$W/v$v/$p/hooks/dk-session-start-path.sh"; done; done
check "one line per plugin and version" 4 "$(grep -c . "$CLAUDE_ENV_FILE")"
for sh in sh bash; do
  check "$sh: the updated version wins" "dk2 dev-kit-core2" "$($sh -c '. "$1"; echo "$(probe-dk) $(probe-dev-kit-core)"' _ "$CLAUDE_ENV_FILE" 2>&1)"
  check "$sh: the old folders are gone and the rest of PATH is unchanged" "$PATH:$W/v2/dk/scripts:$W/v2/dev-kit-core/scripts" "$($sh -c '. "$1"; echo "$PATH"' _ "$CLAUDE_ENV_FILE")"
done
bash "$W/v1/dk/hooks/dk-session-start-path.sh"
check "going back to the old version works too" dk1 "$(bash -c '. "$1"; probe-dk' _ "$CLAUDE_ENV_FILE")"

exit $FAILED
