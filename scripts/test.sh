#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
#
# Compile every *_test.affine suite to a Bun ES module and run it.
# Usage: scripts/test.sh [all|unit|integration]   (default: all)
# A failed assertion throws, so a failing suite exits non-zero.
# The run fails if any suite fails, or if no suite is found.
set -uo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
case "${1:-all}" in
  all) dirs="tests/unit tests/integration" ;;
  unit) dirs="tests/unit" ;;
  integration) dirs="tests/integration" ;;
  *) echo "usage: $0 [all|unit|integration]" >&2; exit 2 ;;
esac

mkdir -p build/tests
# shellcheck disable=SC2086 # dirs is a space-separated list
suites=$(find $dirs -name '*_test.affine' | sort)
[ -n "$suites" ] || { echo "no *_test.affine suites found in: $dirs" >&2; exit 1; }

failed=0; count=0
for src in $suites; do
  count=$((count + 1))
  out="build/tests/$(basename "$src" .affine).bun.js"
  if ! scripts/affinescript.sh compile "$src" -o "$out" >/dev/null; then
    echo "FAIL $src (compile)"; failed=$((failed + 1)); continue
  fi
  if bun "$out"; then echo "ok   $src"; else echo "FAIL $src"; failed=$((failed + 1)); fi
done
echo "$((count - failed))/$count suites passed"
[ "$failed" -eq 0 ]
