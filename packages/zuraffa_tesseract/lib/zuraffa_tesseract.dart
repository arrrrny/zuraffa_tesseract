/// zuraffa_tesseract — Tesseract OCR support for the Zuraffa ecosystem.
///
/// A pure-Dart capability port (`TesseractPort`), a facade
/// (`TesseractService`), typed failures, and a `TesseractModule` for the
/// Zuraffa v8 bootstrap. Platform adapters implement the port over an
/// injected platform channel — the shared envelope machinery lives in
/// `zuraffa_tesseract_platform_interface`.
library;

export 'src/tesseract_engine.dart';
export 'src/tesseract_failure.dart';
export 'src/tesseract_model.dart';
export 'src/tesseract_module.dart';
export 'src/tesseract_port.dart';
export 'src/tesseract_service.dart';
export 'src/tesseract_value.dart';
