import 'dart:async';
import 'dart:developer' as developer;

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

/// Whether [error] is a transport failure rather than a programming error.
///
/// The kernel's [zfaTransportErrorTypeNames] names the `dart:io` /
/// `package:http` transports. A Flutter method channel adds
/// `PlatformException` and `MissingPluginException`, which this pure-Dart
/// package cannot name with an `is` check (it has no Flutter dependency), so
/// the runtime type name is the identity used for all of them.
bool _isTransportError(Object error) {
  final typeName = error.runtimeType.toString();
  return zfaTransportErrorTypeNames.contains(typeName) ||
      typeName == 'PlatformException' ||
      typeName == 'MissingPluginException';
}

/// Copies [value] into a string-keyed map, or answers null when it is not a
/// map whose keys are all strings.
Map<String, Object?>? _stringKeyedMap(Object? value) {
  if (value is! Map) return null;
  final out = <String, Object?>{};
  for (final entry in value.entries) {
    final key = entry.key;
    if (key is! String) return null;
    out[key] = entry.value;
  }
  return out;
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
    } catch (e, stackTrace) {
      developer.log(
        'The platform call "$method" failed',
        name: 'zuraffa_tesseract_platform',
        error: e,
        stackTrace: stackTrace,
      );
      // Only a transport failure is retryable. A deterministic programming
      // error (StateError, TypeError, an assertion) must not reach the caller
      // as a retryable network failure, or a caller that retries on
      // `isRetryable` loops forever.
      if (_isTransportError(e)) {
        return Result.err(
          AppFailure.network(
            message: 'The platform call "$method" failed: $e',
            code: 'channel_error',
            reason: NetworkFailureReason.unknown,
            vendorCode: e.runtimeType.toString(),
          ),
        );
      }
      return Result.err(
        AppFailure.unexpected(
          message: 'The platform call "$method" failed: $e',
          code: 'channel_error',
        ),
      );
    }
    if (raw == null) return const Ok<Map<String, Object?>?, AppFailure>(null);
    final result = _stringKeyedMap(raw);
    if (result == null) {
      return Result.err(
        AppFailure.unexpected(
          message:
              'The platform call "$method" returned a malformed payload: '
              '$raw',
          code: 'malformed_response',
        ),
      );
    }
    final error = result['error'];
    if (error is Map) {
      final payload = _stringKeyedMap(error);
      if (payload == null) {
        return Result.err(
          AppFailure.unexpected(
            message:
                'The platform call "$method" returned a malformed error '
                'payload: $error',
            code: 'malformed_response',
          ),
        );
      }
      final code = payload['code'];
      final message = payload['message'];
      if (code is! String? || message is! String?) {
        return Result.err(
          AppFailure.unexpected(
            message:
                'The platform call "$method" returned a malformed error '
                'payload: $payload',
            code: 'malformed_response',
          ),
        );
      }
      return Result.err(
        mapNativeError?.call(code ?? 'unknown', message ?? '') ??
            tesseractAppFailure(code ?? 'unknown', message ?? ''),
      );
    }
    return Ok<Map<String, Object?>?, AppFailure>(result);
  }
}
