#!/usr/bin/env bash
# Thin adapter over the shared gate (`zuraffa_mutation_gate`).
#
# The model — scope parsing, shard partition and manifest emission, report
# grading, diff scoping, survivor survey — lives in the published package so
# every zuraffa repo runs one gate instead of a forked copy. What remains here
# is this workspace's configuration: each package owns its `mutation-scope.xml`
# (the hand-written half of its `lib/`) and is swept from its own root, because
# `mutation_test` reports classnames relative to the package it ran in.
#
# Usage:
#   scripts/mutation_gate.sh                       # every package, plan/grade
#   scripts/mutation_gate.sh packages/<name>       # one package
#   scripts/mutation_gate.sh packages/<name> --run mutation-scope.xml # sweep + grade one package
#                                                (`--run` takes the config to sweep)
#   scripts/mutation_gate.sh packages/<name> --list-scope
#   scripts/mutation_gate.sh packages/<name> --report mutation-out/mutation-test.xunit.xml
#
# Any flag after the optional package path is forwarded to the gate unchanged.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"

target=""
if [ $# -gt 0 ] && [ -d "$1" ]; then
    target="$1"
    shift
fi

if [ -n "$target" ]; then
    targets=("$target")
else
    targets=("$REPO_ROOT"/packages/*)
fi

for package in "${targets[@]}"; do
    package="$(cd "$package" && pwd)"
    if [ ! -f "$package/mutation-scope.xml" ]; then
        echo "mutation_gate: no mutation-scope.xml in $package" >&2
        exit 2
    fi
    echo "mutation_gate: $(basename "$package")" >&2
    (
        cd "$package"
        dart run zuraffa_mutation_gate:zmutation_gate \
            --root "$package" \
            --config mutation-scope.xml \
            --lib-path lib \
            --exclude 'lib/**/*.zorphy.dart' \
            --exclude 'lib/**/*.g.dart' \
            "$@"
    )
done
