/// zuraffa_tesseract_web — Tesseract OCR adapter for Web.
///
/// Bridges [TesseractPort] to the `tesseract_ocr` Web plugin (tesseract.js
/// WebAssembly) over an injected JS interop transport.
library;

export 'src/register.dart';
export 'src/web_tesseract_channel.dart';
export 'src/web_tesseract_port.dart';
