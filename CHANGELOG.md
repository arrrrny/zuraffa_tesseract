## 8.0.0-dev.82 - 2027-01-02

- Lockstep 8.0.0-dev.82 release: `zorphy`/`zorphy_annotation ^5.0.1`, `zuraffa_core ^8.0.0-dev.82`, `zuraffa_ci ^1.5.16`, `zuraffa_mutation_gate ^0.20.7`, `zuraffa_mutation_test ^2.0.13`, Dart `^3.14.0`.

## 8.0.0-dev.72 - 2026-12-30

Release 8.0.0-dev.72: core/codegen 8.0.0-dev.72, zorphy 3.11.8, zuraffa_ci 1.5.13, mutation_test 2.0.11, mutation_gate 0.20.2

## 8.0.0-dev.70 - 2026-12-28

Mono-version alignment to 8.0.0-dev.70 (zuraffa_core ^8.0.0-dev.70, zorphy 3.11.7, zuraffa_ci 1.5.12, mutation_gate 0.20.1, mutation_test 2.0.9).

## 8.0.0-dev.58 - 2026-12-21

### Changed
- Mono-version alignment to 8.0.0-dev.58: fleet deps and the mutation toolchain floors move together.

## 8.0.0-dev.41

- Lockstep `8.0.0-dev.41` across the workspace, on `zuraffa_core ^8.0.0-dev.41`.
- Federated repair: `zuraffa_tesseract_platform` is now
  `zuraffa_tesseract_platform_interface`; the adapters depend on the
  `tesseract_ocr` native plugin instead of declaring plugin classes nothing
  implements; `TesseractPort` is a `ZfaPlatformPort` and
  `TesseractModule.stop()` disposes it.
- `ZfaContext` is enforced at every platform call through
  `ZfaPlatformCallGuard`; recognition offloads its pure halves through
  `ZfaComputePool`; `loadModel` persists traineddata in a `TesseractModelStore`
  instead of discarding it.
- Strict `analysis_options.yaml` (lints ^6.1.0), `api.txt` goldens,
  `zuraffa_mutation_gate` scope, and a hardened multi-OS launch CI.

## 7.4.2 - 2026-11-14

- Fleet version alignment to `7.4.2` across all `zuraffa_tesseract` packages.
- Add Apple Vision and Tesseract LSTM engine selection (`TesseractEngine.vision`, `tesseract`, `defaultEngine`) with platform validation.