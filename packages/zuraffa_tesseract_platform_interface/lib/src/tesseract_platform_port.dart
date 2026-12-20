import 'package:zuraffa_core/zuraffa_core.dart';

/// The contract token a Tesseract platform implementation answers from
/// [TesseractPlatformPort.verifyToken].
///
/// Bump it when the port contract changes shape: an adapter built against an
/// older token is then rejected instead of being bound to a contract it does
/// not extend.
const String tesseractPlatformContractToken =
    'zuraffa_tesseract.platform_interface.v1';

/// The kernel-facing contract every Tesseract platform implementation proves
/// it extends (zuraffa_codegen#751, zuraffa_core#362).
///
/// It is deliberately the narrow seam between the kernel and an OS
/// implementation: the domain port (`TesseractPort`) lives in the app-facing
/// `zuraffa_tesseract` package and implements this contract. An
/// implementation that cannot answer [verifyToken] with
/// [tesseractPlatformContractToken] was not built against this interface.
abstract interface class TesseractPlatformPort implements ZfaPlatformPort {
  /// Proves this implementation was built against the contract declared by
  /// this package: [tesseractPlatformContractToken].
  String verifyToken();
}
