#!/usr/bin/env bash
# Test for bin/dk-wiki-retrieve-setup.sh. Exit 0 = every assertion passed.
#
# Each case builds a throwaway repo with a two-note vault and runs the provisioner against it via
# --root, so nothing here touches a real project. The provisioner shells out to claude-obsidian's
# python; when that is not installed the build cases are skipped rather than failed — they are not
# what this file is guarding.
#
# The .gitignore cases carry most of the weight. That logic was wrong twice: first matching a
# literal line (so a negation got silently overridden), then trusting `git check-ignore` alone
# (which reports a trailing negation as `::`, indistinguishable from never-mentioned).

SCRIPT="$(cd "$(dirname "$0")/.." && pwd)/dk-wiki-retrieve-setup.sh"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

PASS=0
FAIL=0
report() {
  if [ "$1" = ok ]; then PASS=$((PASS + 1)); printf 'ok   %s\n' "$2"
  else FAIL=$((FAIL + 1)); printf 'FAIL %s%s\n' "$2" "${3:+ — $3}"; fi
}
eq() { # <name> <actual> <expected>
  [ "$2" = "$3" ] && report ok "$1" || report fail "$1" "expected '$3', got '$2'"
}

# repo <name> [--no-git] [--no-vault] → prints the repo path
repo() {
  local d="$WORK/$1" git=1 vault=1; shift
  for a in "$@"; do case "$a" in --no-git) git="" ;; --no-vault) vault="" ;; esac; done
  mkdir -p "$d"
  [ -n "$git" ] && git -C "$d" init -q .
  if [ -n "$vault" ]; then
    mkdir -p "$d/wiki"
    printf -- '---\ntype: 1\n---\n\nRedis over LISTEN/NOTIFY for sessions.\n' > "$d/wiki/a.md"
    printf -- '---\ntype: 2\n---\n\nCheckout 500s were a pool leak in the retry wrapper.\n' > "$d/wiki/b.md"
  fi
  printf '%s' "$d"
}
run() { OUT="$(bash "$SCRIPT" --root "$1" "${@:2}" 2>&1)"; RC=$?; }

python3 -c 'import sys' 2>/dev/null && HAVE_PY=1 || HAVE_PY=""

# --- guards: refuse to provision what cannot be provisioned -----------------------------------
run "$(repo novault --no-vault)"
eq "no wiki/ → exits 3" "$RC" 3
D="$(repo emptyvault --no-vault)"; mkdir -p "$D/wiki"
run "$D"
eq "wiki/ with no notes → exits 3" "$RC" 3

run "$(repo badflag)" --nonsense
eq "unknown flag → exits 2" "$RC" 2

# --- --check is read-only ----------------------------------------------------------------------
D="$(repo checkmode)"
run "$D" --check
eq "--check exits 0" "$RC" 0
eq "--check provisions nothing" "$([ -d "$D/docs/state/wiki-tools" ] && echo yes || echo no)" "no"
printf '%s' "$OUT" | grep -q 'NOT provisioned' \
  && report ok "--check reports the unprovisioned state" \
  || report fail "--check reports the unprovisioned state" "$OUT"

# --- .gitignore: write only when the file says NOTHING about the path --------------------------
if [ -n "$HAVE_PY" ]; then
  D="$(repo gi-fresh)"; run "$D"; run "$D"    # twice: the rule must not accumulate
  eq "fresh repo, provisioned twice → exactly one rule" \
     "$(grep -c '^docs/state/wiki-tools/$' "$D/.gitignore")" "1"

  # The case that regressed: a deliberate negation must survive a re-provision.
  D="$(repo gi-negated)"
  printf 'docs/state/wiki-tools/\n!docs/state/wiki-tools/\n' > "$D/.gitignore"
  run "$D"
  eq "operator negation → .gitignore untouched" "$(wc -l < "$D/.gitignore" | tr -d ' ')" "2"
  printf '%s' "$OUT" | grep -q 'does not ignore it' \
    && report ok "operator negation → says so rather than silently complying" \
    || report fail "operator negation → says so rather than silently complying" "$OUT"

  # A broader scaffold rule already covers it; appending ours would be a duplicate.
  D="$(repo gi-broader)"; printf 'docs/state/\n' > "$D/.gitignore"; run "$D"
  eq "broader rule already covers it → no duplicate" \
     "$(wc -l < "$D/.gitignore" | tr -d ' ')" "1"

  D="$(repo gi-unrelated)"; printf 'node_modules/\n' > "$D/.gitignore"; run "$D"
  eq "unrelated rules only → path ends up ignored" \
     "$(git -C "$D" check-ignore -q 'docs/state/wiki-tools/' && echo yes || echo no)" "yes"

  D="$(repo gi-nogit --no-git)"; run "$D"
  eq "not a git repo → writes no .gitignore" \
     "$([ -f "$D/.gitignore" ] && echo yes || echo no)" "no"

  # --- provisioning is idempotent and leaves a queryable index --------------------------------
  D="$(repo build)"; run "$D"
  eq "provision exits 0" "$RC" 0
  eq "index is written" "$([ -s "$D/docs/state/wiki-tools/.vault-meta/bm25/index.json" ] && echo yes || echo no)" "yes"
  eq "vault symlink resolves" "$([ -d "$D/docs/state/wiki-tools/wiki" ] && echo yes || echo no)" "yes"
  run "$D"
  printf '%s' "$OUT" | grep -q 'chunks_unchanged=2' \
    && report ok "re-provision re-chunks nothing" \
    || report fail "re-provision re-chunks nothing" "$OUT"
  run "$D" --check
  printf '%s' "$OUT" | grep -q 'status:  provisioned' \
    && report ok "--check reports the provisioned state" \
    || report fail "--check reports the provisioned state" "$OUT"
else
  printf 'skip python3 unavailable — build and .gitignore cases skipped\n'
fi

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
