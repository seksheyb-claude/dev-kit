#!/usr/bin/env bash
# Find the test that leaves a file or folder behind, by running test files one at a time.
# Usage: find-polluter.sh <path_to_check> <test_glob> [test command, default: npm test --]
# Example: find-polluter.sh .git 'src/*.test.ts' npx vitest run
# Exit: 0 = no polluter, 1 = polluter found, 2 = could not check.

set -u

if [ $# -lt 2 ]; then
  sed -n '3,5s/^# //p' "$0" >&2
  exit 2
fi

target="$1"
glob="./${2#./}"
glob="${glob//\*\*\//*}"   # src/**/*.test.ts also covers files directly in src/
shift 2
[ $# -eq 0 ] && set -- npm test --

if [ -e "$target" ]; then
  echo "$target already exists. Remove it first, or every test looks clean." >&2
  exit 2
fi

files=()
while IFS= read -r f; do files+=("$f"); done < <(find . -path ./node_modules -prune -o -type f -path "$glob" -print | sort)
if [ ${#files[@]} -eq 0 ]; then
  echo "No test files match $glob" >&2
  exit 2
fi

n=0
for f in "${files[@]}"; do
  n=$((n + 1))
  echo "[$n/${#files[@]}] $f"
  "$@" "$f" > /dev/null 2>&1 < /dev/null
  if [ $? -eq 127 ]; then
    echo "Command not found: $1" >&2
    exit 2
  fi
  if [ -e "$target" ]; then
    echo "Polluter: $f created $target"
    exit 1
  fi
done

echo "None of ${#files[@]} test files created $target"
