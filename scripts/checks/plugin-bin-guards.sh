#!/usr/bin/env bash
# claude.ai and Cowork do not install a plugin that has a top-level bin/ directory. Executables go
# in scripts/, which each plugin's SessionStart hook puts on PATH.
#
# Usage: bash scripts/checks/plugin-bin-guards.sh
# Exit code: 0 = passed, 1 = at least one plugin has bin/.

set -u
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

fail=0
for p in plugins/*/; do
  [ -e "${p}bin" ] && { echo "FAIL: ${p}bin exists — claude.ai will not install this plugin; use ${p}scripts/"; fail=1; }
done
[ "$fail" -eq 0 ] && echo "PASS: no plugin has a top-level bin/"
exit "$fail"
