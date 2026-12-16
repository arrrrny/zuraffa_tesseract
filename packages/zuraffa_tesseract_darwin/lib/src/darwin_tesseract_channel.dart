import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

/// The Darwin channel: the shared [TesseractPlatformEnvelope] machinery.
///
/// The envelope owns the timeout, the [ZfaContext] enforcement and error
/// normalization, so no adapter can leak a raw native exception past the
/// boundary.
class DarwinTesseractChannel {
  final ChannelInvoke invoke;
  final Duration timeout;

  const DarwinTesseractChannel({
    required this.invoke,
    this.timeout = const Duration(seconds: 30),
  });

  Future<Result<Map<String, Object?>?, AppFailure>> call(
    String method,
    Map<String, Object?> args, {
    required ZfaContext context,
  }) => TesseractPlatformEnvelope(
    invoke: invoke,
    timeout: timeout,
  ).call(method, args, context: context);
}
