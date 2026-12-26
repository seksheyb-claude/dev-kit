#!/usr/bin/env bash
# Guard for the specify interview (it absorbed the former product-framing skill).
#
# The defect it was written for: the premise check was reachable only from the startup diagnostic, so
# the default path went from questions straight to approaches. It must run on every path, before an
# approach is proposed, and the user must be able to disagree with it. The spec must also pass the
# readiness check and get the user's approval before the scope gate reviews it.
#
# Usage: bash scripts/checks/specify-premise-guards.sh
# Exit code: 0 = all checks passed, 1 = at least one check failed.
set -u
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

DIR="plugins/dev-kit-core/skills/specify"
F="$DIR/SKILL.md"
[ -f "$F" ] || { echo "FAIL: $F not found"; exit 1; }
fail=0
bad() { echo "FAIL: $1"; fail=1; }
# section <start regex> <end regex>: the lines from start up to the next end match, on one line
section() { awk -v s="$1" -v e="$2" 'f && $0 ~ e {exit} $0 ~ s {f=1} f' "$F" | tr '\n' ' ' | tr -s ' '; }

echo "== Check 1: the premise check runs on every path, before an approach =="
interview="$(awk '/^## The interview/{f=1;next} f&&/^## /{exit} f' "$F")"
premise="$(grep -n 'Premise check' <<<"$interview" | head -1 | cut -d: -f1)"
approach="$(grep -nE '^\*\*[0-9]+\. Approach' <<<"$interview" | head -1 | cut -d: -f1)"
if [ -z "$premise" ] || [ -z "$approach" ]; then
  bad "the interview has no premise check, or no approach step"
elif [ "$premise" -ge "$approach" ]; then
  bad "the premise check does not come before the approach step"
fi
block="$(section '^[*][*][0-9]+[.] Premise check' '^[*][*][0-9]+[.] Approach')"
grep -qi 'on every path' <<<"$block" || bad "the premise check no longer applies to every path"
grep -qiE 'agree or disagree' <<<"$block" || bad "premises are no longer statements the user can agree or disagree with"
grep -qi 'loop back' <<<"$block" || bad "disagreement no longer loops back"
grep -qi 'already agreed' <<<"$block" || bad "premises agreed in a diagnostic would be derived again"
for r in product-diagnostic idea-validation; do
  grep -q "references/$r.md" "$F" || bad "SKILL.md does not reach references/$r.md"
done
grep -qi 'premise check' "$DIR/references/product-diagnostic.md" || bad "the diagnostic does not return to the premise check"
grep -qi 'interview in' "$DIR/references/idea-validation.md" || bad "the validation does not return to the interview"

echo "== Check 2: readiness check and approval come before the scope gate =="
ready="$(section '^## Readiness check' '^## Approval')"
grep -q 'checklists/requirements.md' <<<"$ready" || bad "the readiness checklist is no longer written"
grep -q 'references/clarification-pass.md' <<<"$ready" || bad "the readiness check no longer runs the clarification pass"
grep -q 'NEEDS CLARIFICATION' <<<"$ready" || bad "open markers no longer fail the readiness check"
approval="$(awk '/^## Approval/{f=1;next} f' "$F" | tr '\n' ' ')"
grep -qi 'wait for their answer' <<<"$approval" || bad "the skill no longer waits for the user's approval"
grep -q 'spec-review-cpo' <<<"$approval" || bad "the approved spec no longer goes to the scope gate"

echo "== Check 3: every reference file SKILL.md names exists =="
for r in $(grep -oE '`references/[a-z-]+\.md`' "$F" | tr -d '`' | sort -u); do
  case "$r" in references/doc-sitemap.md|references/first-principles.md) continue ;; esac  # other owners
  [ -f "$DIR/$r" ] || bad "$F names $r, which does not exist"
done

echo
if [ "$fail" -eq 0 ]; then echo "All checks passed."; else echo "One or more checks FAILED."; fi
exit "$fail"
