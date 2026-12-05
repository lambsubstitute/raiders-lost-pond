#!/usr/bin/env bash
# Runs every tests/*_test.gd headless in the real game. Exit code is non-zero if any fail.
#   tests/run_tests.sh            all tests
#   tests/run_tests.sh layout     one test
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
names=("$@")
if [ ${#names[@]} -eq 0 ]; then
  for f in tests/*_test.gd; do b=$(basename "$f" _test.gd); names+=("$b"); done
fi
fail=0
for n in "${names[@]}"; do
  echo "== $n"
  out=$(RLP_TEST="$n" timeout 300 "$GODOT" --headless --path . 2>&1)
  code=$?
  echo "$out" | grep -E "^\[(pass|fail|result)\]|SCRIPT ERROR|ERROR: .*\.gd" | grep -v "RID allocations"
  [ $code -ne 0 ] && fail=1
done
exit $fail
