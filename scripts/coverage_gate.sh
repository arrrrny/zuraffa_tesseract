#!/usr/bin/env bash
# Fail-closed coverage gate for packages/zuraffa_tesseract/lib/.
#
# Runs the suite with coverage through `zci coverage`, grades lib/ against
# the floor in coverage-floor.txt, and fails when the coverage drops below
# the floor or the suite is red. zci exits non-zero on a red suite (3), a
# missing lcov (2) and a sub-floor number (1); this wrapper propagates all
# of those and adds the total == 0 case (see the guard below the run).
#
# Usage:
#   scripts/coverage_gate.sh [--floor FILE] [--lcov PATH] [--lcov-input PATH]
# Defaults: --floor coverage-floor.txt (repo root), --lcov
#   packages/zuraffa_tesseract/coverage/lcov.info, and suite mode (no
#   --lcov-input: runs the suite). With --lcov-input the given lcov is
#   graded instead of running the suite (used by test/coverage_gate_test.dart).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FLOOR="$ROOT/coverage-floor.txt"
LCOV="$ROOT/packages/zuraffa_tesseract/coverage/lcov.info"
LCOV_INPUT=""

while [ $# -gt 0 ]; do
  case "$1" in
    --floor) FLOOR="$2"; shift 2 ;;
    --lcov) LCOV="$2"; shift 2 ;;
    --lcov-input) LCOV_INPUT="$2"; shift 2 ;;
    -h|--help) sed -n '2,20p' "${BASH_SOURCE[0]}"; exit 0 ;;
    *) echo "coverage_gate: unknown argument: $1" >&2; exit 2 ;;
  esac
done

[ -f "$FLOOR" ] || { echo "FAIL: floor file not found: $FLOOR" >&2; exit 1; }
if [ -n "$LCOV_INPUT" ]; then
  [ -f "$LCOV_INPUT" ] || { echo "FAIL: lcov not found: $LCOV_INPUT" >&2; exit 1; }
  [ -s "$LCOV_INPUT" ] || { echo "FAIL: lcov empty: $LCOV_INPUT" >&2; exit 1; }
fi

JSON_LOG="$(mktemp)"
LOG_LOG="$(mktemp)"
trap 'rm -f "$JSON_LOG" "$LOG_LOG"' EXIT

cd "$ROOT/packages/zuraffa_tesseract"
set +e
if [ -n "$LCOV_INPUT" ]; then
  dart run zuraffa_ci:zci coverage --lcov-input "$LCOV_INPUT" \
    --floor-file "$FLOOR" --test-concurrency 2 --json >"$JSON_LOG" 2>"$LOG_LOG"
else
  dart run zuraffa_ci:zci coverage --floor-file "$FLOOR" --lcov "$LCOV" \
    --test-concurrency 2 --json >"$JSON_LOG" 2>"$LOG_LOG"
fi
ZCI_EXIT=$?
set -e

cat "$LOG_LOG" >&2

if [ "$ZCI_EXIT" -ne 0 ]; then
  echo "FAIL: zci coverage exited $ZCI_EXIT (red suite / missing lcov / below floor)" >&2
  exit "$ZCI_EXIT"
fi

# zci reports a measured tree with 0 executable lines as a VACUOUS PASS
# (exit 0, "passed": true, percent 100). The issue requires total == 0 to
# fail, so reject the vacuous report explicitly rather than trusting the
# exit code alone.
if grep -q '"vacuous"[[:space:]]*:[[:space:]]*true' "$JSON_LOG"; then
  echo "FAIL: coverage is vacuous — 0 executable lines in lib/ (total == 0)" >&2
  exit 1
fi

if [ -z "$LCOV_INPUT" ]; then
  [ -s "$LCOV" ] || { echo "FAIL: lcov missing or empty: $LCOV" >&2; exit 1; }
fi

echo "OK: coverage floor met (see report above)"