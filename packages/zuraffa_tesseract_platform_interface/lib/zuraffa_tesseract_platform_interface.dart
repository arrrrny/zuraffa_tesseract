/// The kernel-facing contract of the `zuraffa_tesseract` federated plugin.
///
/// It carries only the platform-port seam (`ZfaPlatformPort` plus
/// [TesseractPlatformPort.verifyToken]) and depends on `zuraffa_core` alone:
/// the domain types, the channel envelope and the traineddata lifecycle live
/// in the app-facing `zuraffa_tesseract` package, which implements this
/// contract.
library;

export 'src/tesseract_platform_port.dart';
