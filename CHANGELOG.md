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