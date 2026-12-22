#!/usr/bin/env bash
# Proves that a test fails on the base branch and passes with your change, without a second
# checkout: it swaps only the source files you changed back to the base version, runs the test,
# then restores your files and runs it again. Installed dependencies are reused as they are.
# Usage: prove_fail_first.sh BASE_REF "TEST_COMMAND" SOURCE_PATH...
# Example: prove_fail_first.sh origin/main "vendor/bin/phpunit --filter testX" src/Foo.php
# Only list the files of the fix, never the test files: new, changed or uncommitted test files
# are left exactly as they are, so the new test runs against the old code.
set -uo pipefail

base="${1:?usage: prove_fail_first.sh BASE_REF \"TEST_COMMAND\" SOURCE_PATH...}"
cmd="${2:?usage: prove_fail_first.sh BASE_REF \"TEST_COMMAND\" SOURCE_PATH...}"
shift 2
[ "$#" -gt 0 ] || { echo "error: list at least one changed source file" >&2; exit 2; }

backup="$(mktemp -d)"
restore() {
  for p in "$@"; do
    if [ -e "$backup/$p" ]; then mkdir -p "$(dirname "$p")" && cp -p "$backup/$p" "$p"; else rm -f "$p"; fi
  done
}
trap 'restore "$@"; rm -rf "$backup"' EXIT INT TERM

for p in "$@"; do
  [ -e "$p" ] && { mkdir -p "$backup/$(dirname "$p")"; cp -p "$p" "$backup/$p"; }
  if git cat-file -e "$base:$p" 2>/dev/null; then git show "$base:$p" > "$p"; else rm -f "$p"; fi
done

echo "== BEFORE: $base version of: $*"
bash -o pipefail -c "$cmd"; before=$?

restore "$@"
for p in "$@"; do
  if [ -e "$backup/$p" ] && ! cmp -s "$backup/$p" "$p"; then echo "error: $p was not restored" >&2; exit 3; fi
done

echo "== AFTER: your version"
bash -o pipefail -c "$cmd"; after=$?

echo "== Result: before exit=$before, after exit=$after"
if [ "$before" -ne 0 ] && [ "$after" -eq 0 ]; then
  echo "PROVEN: the test fails without the change and passes with it."
elif [ "$before" -eq 0 ]; then
  echo "NOT PROVEN: the test already passes without the change, so it does not cover the bug."; exit 1
else
  echo "NOT PROVEN: the test still fails with the change."; exit 1
fi
