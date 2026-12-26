# Chore Assessment: standardize zuraffa_ci on ^1.5.7

- **Slug**: zuraffa-ci-standardize
- **Created**: 2026-12-26T00:00:00Z
- **Source**: pasted text — arrrrny/zuraffa_tesseract issue #10 ("chore(ci): standardize zuraffa_ci (bump, zci_engine.sh)"), audited state 2026-12-25
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #10 asks to bring `zuraffa_tesseract` onto the standardized `zuraffa_ci`
(`^1.5.7`) local + hosted CI contract in one PR. Audited state (2026-12-25):
`zuraffa_ci` in `pubspec.yaml` is `^1.5.2`; `scripts/local_ci.sh` is present but
is the bare `zci init` wrapper with no engine guard; `scripts/zci_engine.sh`
is missing. The repo calls `arrrrny/zuraffa_ci` reusable workflows (target
`reusable-dart.yml`) and already has `ci.yml` + `mutation.yml`.

## Summary

Bump the `zuraffa_ci` dev-dependency constraint from `^1.5.2` to `^1.5.7`, add
the canonical `scripts/zci_engine.sh` activation contract (pinned to default
`^1.5.7`, executable), and make `scripts/local_ci.sh` source it and run
`zci_engine_guard || exit 2` before invoking `zuraffa_ci:local_ci`, so the local
gate provably runs a satisfying engine. This is a chore: tooling/CI standardization,
no behavior change to the plugin itself.

## Constitution Check

No `.specify/constitution.md` exists in this checkout, so no repo principles
constrain the approach. The change respects the repo's own conventions: it does
not add a committed `pubspec.lock` (the repo gitignores it and tracks none), does
not introduce `path:` overrides, and keeps the change inside the four files the
issue names.

## Affected Paths

- `pubspec.yaml:21` — `zuraffa_ci: ^1.5.2` → `^1.5.7` (workspace root dev_dependencies).
- `scripts/zci_engine.sh` — NEW: canonical activation contract from
  `zuraffa_ci` 1.5.7 (`scripts/zci_engine.sh`, byte-identical in logic to
  `zuraffa_core` 8.0.0-dev.67), with `ZURAFFA_CI_VERSION` defaulting to `^1.5.7`,
  mode `+x`.
- `scripts/local_ci.sh` — source `zci_engine.sh` and call
  `zci_engine_guard || exit 2` before `exec dart run zuraffa_ci:local_ci "$@"`.
- `.specify/chores/zuraffa-ci-standardize/assessment.md` — this assessment (repo chore artifact).

No `pubspec.lock` is tracked or committed (gitignored); `dart pub get` must
resolve `^1.5.7` from the hosted registry with zero `path:` overrides.

## Proposed Approach

**Preferred**: (1) edit `pubspec.yaml` to `^1.5.7`; (2) copy the canonical
`zuraffa_ci` 1.5.7 `scripts/zci_engine.sh` into the repo, `chmod +x`, and change
only its default pin `${ZURAFFA_CI_VERSION:-^1.0.0}` → `^1.5.7`; (3) rewrite
`scripts/local_ci.sh` to source it and guard before the engine call;
(4) `dart pub get` to prove clean registry resolution; (5) verify
`bash scripts/local_ci.sh --dry-run` exits 0 with the job plan and
`dart run zuraffa_ci:zci version --satisfies "^1.5.7"` exits 0; (6) run the full
local gate once before pushing; (7) commit, push `feat/issue-10`, open one PR
with 1:1 acceptance parity and `Closes #10`.

**Alternatives**: export `ZURAFFA_CI_VERSION` from `local_ci.sh` instead of
defaulting it in `zci_engine.sh` — rejected; the brief puts the default in the
engine file and the acceptance requires the guard to enforce `^1.5.7`.

**Paths likely to change**: `pubspec.yaml`, `scripts/zci_engine.sh` (new),
`scripts/local_ci.sh`.

**Verification to run**:
- `bash -n scripts/zci_engine.sh scripts/local_ci.sh` (syntax).
- `bash scripts/local_ci.sh --dry-run` exits 0, prints the standardized job plan.
- `dart run zuraffa_ci:zci version --satisfies "^1.5.7"` exits 0.
- full `bash scripts/local_ci.sh` gate green (run once before the final push).

## Risks & Considerations

- `zuraffa_ci` 1.5.7 ships `zfa`; the bump could shift `zfa proof check` /
  `zfa tdd verify` output — mitigated by running the full local gate once.
- The repo has no committed lockfile; resolution is proven by `dart pub get`
  from the registry, not by a committed pin.
- `ci.yml` triggers are parked to `workflow_dispatch` (repo convention), so the
  operative gate is `scripts/local_ci.sh` running those jobs locally.

## Open Questions

- none blocking; the repo does not track `pubspec.lock`, so "refresh" means
  clean registry resolution via `dart pub get` rather than a committed diff.
