/// zuraffa_tesseract — Tesseract OCR support for the Zuraffa ecosystem.
///
/// A pure-Dart capability port (`TesseractPort`), a facade
/// (`TesseractService`), typed failures, and a `TesseractModule` for the
/// Zuraffa v8 bootstrap. Platform adapters implement the port over an
/// injected platform channel; the kernel-facing contract lives in
/// `zuraffa_tesseract_platform_interface` and is re-exported here.
library;

export 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

export 'src/tesseract_engine.dart';
export 'src/tesseract_failure.dart';
export 'src/tesseract_model.dart';
export 'src/tesseract_model_lifecycle.dart';
export 'src/tesseract_model_store.dart';
export 'src/tesseract_module.dart';
export 'src/tesseract_platform_envelope.dart';
export 'src/tesseract_port.dart';
export 'src/tesseract_service.dart';
export 'src/tesseract_value.dart';
