import 'dart:async';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

/// The injected transport seam: the consuming app (or native shell) supplies
/// the actual channel call.
typedef ChannelInvoke =
    FutureOr<Object?> Function(String method, Map<String, Object?> args);

/// The adapter's taxonomy hook: map a native code to a typed failure, or
/// return null to fall through to the shared default mapping.
typedef AppFailureMapper = AppFailure? Function(String code, String message);

/// Sentinel for the envelope's own timeout: thrown by the `onTimeout`
/// callback and converted to a typed `timeout` failure — never observable
/// outside [TesseractPlatformEnvelope.call].
class _EnvelopeTimeout implements Exception {
  const _EnvelopeTimeout();
}

/// The shared channel envelope: every adapter platform call goes through
/// [call] — success payloads decode to the returned map, native error
/// payloads and thrown transport failures surface as typed [AppFailure]s,
/// and a call past [timeout] surfaces as a retryable timeout.
class TesseractPlatformEnvelope {
  final ChannelInvoke invoke;
  final Duration timeout;
  final AppFailureMapper? mapNativeError;

  const TesseractPlatformEnvelope({
    required this.invoke,
    this.mapNativeError,
    this.timeout = const Duration(seconds: 30),
  });

  Future<Result<Map<String, Object?>?, AppFailure>> call(
    String method,
    Map<String, Object?> args,
  ) async {
    Object? raw;
    try {
      raw = await Future.sync(
        () => invoke(method, args),
      ).timeout(timeout, onTimeout: () => throw const _EnvelopeTimeout());
    } on _EnvelopeTimeout {
      return Result.err(
        AppFailure.timeout(
          message: 'The platform call "$method" exceeded the timeout window.',
          code: 'timeout',
        ),
      );
    } catch (e) {
      return Result.err(
        AppFailure.network(
          message: 'The platform call "$method" failed: $e',
          code: 'channel_error',
          reason: NetworkFailureReason.unknown,
          vendorCode: e.runtimeType.toString(),
        ),
      );
    }
    if (raw == null) return const Ok<Map<String, Object?>?, AppFailure>(null);
    if (raw is! Map) {
      return Result.err(
        AppFailure.unexpected(
          message:
              'The platform call "$method" returned a non-map payload: '
              '$raw',
          code: 'malformed_response',
        ),
      );
    }
    final result = Map<String, Object?>.from(raw);
    final error = result['error'];
    if (error is Map) {
      final payload = Map<String, Object?>.from(error);
      final code = (payload['code'] as String?) ?? 'unknown';
      final message = (payload['message'] as String?) ?? '';
      return Result.err(
        mapNativeError?.call(code, message) ??
            tesseractAppFailure(code, message),
      );
    }
    return Ok<Map<String, Object?>?, AppFailure>(result);
  }
}
