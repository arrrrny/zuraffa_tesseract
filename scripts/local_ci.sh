#!/usr/bin/env sh
# The local gate: zci reproduces this repository's pull_request workflows.
# The engine pin (ZURAFFA_CI_VERSION, default ^1.5.7) is enforced before any
# job runs so the gate never executes against a stranger engine.
set -eu
. "$(dirname "$0")/zci_engine.sh"
zci_engine_guard || exit 2
exec dart run zuraffa_ci:local_ci "$@"
