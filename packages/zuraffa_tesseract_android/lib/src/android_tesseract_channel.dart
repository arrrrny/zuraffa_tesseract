import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

/// The Android channel: the shared [TesseractPlatformEnvelope] machinery.
///
/// The Java plugin answers `extractText` with a bare string rather than a map,
/// so [callText] unwraps that shape before the envelope's map contract is
/// applied to it.
class AndroidTesseractChannel {
  final ChannelInvoke invoke;
  final Duration timeout;

  const AndroidTesseractChannel({
    required this.invoke,
    this.timeout = const Duration(seconds: 30),
  });

  /// Recognizes [args] under [context] and returns the extracted text, or null
  /// when the engine produced nothing.
  Future<Result<String?, AppFailure>> callText(
    String method,
    Map<String, Object?> args, {
    required ZfaContext context,
  }) async {
    final result = await TesseractPlatformEnvelope(
      invoke: (String m, Map<String, Object?> a) async {
        final Object? raw = await invoke(m, a);
        // The plugin returns the text itself, not a payload map.
        if (raw is String) return <String, Object?>{'text': raw};
        return raw;
      },
      timeout: timeout,
    ).call(method, args, context: context);
    return result.flatMap((payload) {
      final raw = payload?['text'];
      if (raw == null) return const Ok<String?, AppFailure>(null);
      // A non-string `text` is a typed `malformed_value` failure, never a raw
      // TypeError escaping the boundary.
      return TesseractText.decode(raw).map((text) => text.text);
    });
  }
}
