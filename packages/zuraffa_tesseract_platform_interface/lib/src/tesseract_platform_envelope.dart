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

/// The kernel's transport recognition, applied ahead of the platform
/// taxonomy: `SocketException`/`ClientException` are transient transport
/// failures, and the platform mapper would classify them as non-retryable
/// native errors ([zfaTransportErrorTypeNames] is their single definition).
final ZfaFailureClassifier<AppFailure> _transportClassifier =
    ZfaTransportFailureClassifier<AppFailure>(
      (message) => AppFailure.network(message: message),
    );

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
/// payloads surface as typed [AppFailure]s, a call past [timeout] surfaces as
/// a retryable timeout, and the caller's [ZfaContext] is enforced on both
/// sides of the call by the kernel's [ZfaPlatformCallGuard]
/// (zuraffa_core#362).
class TesseractPlatformEnvelope {
  final ChannelInvoke invoke;
  final Duration timeout;
  final AppFailureMapper? mapNativeError;
  final ZfaPlatformCallGuard guard;

  const TesseractPlatformEnvelope({
    required this.invoke,
    this.mapNativeError,
    this.timeout = const Duration(seconds: 30),
    this.guard = const ZfaPlatformCallGuard(),
  });

  /// Invokes [invoke] under [context].
  ///
  /// The guard checks [context] BEFORE the call (a cancelled or expired call
  /// never reaches the platform), bounds the await by the context's deadline,
  /// checks it AFTER the call (a value that arrived after a cancel is
  /// discarded in favour of the abort failure), and maps every thrown error
  /// through the kernel's [ZfaPlatformFailureMapper] taxonomy.
  Future<Result<Map<String, Object?>?, AppFailure>> call(
    String method,
    Map<String, Object?> args, {
    required ZfaContext context,
  }) async {
    final guarded = await guard.run<Object?>(
      () => _invokeClassified(method, args).timeout(
        timeout,
        // The mapper returns an existing AppFailure unchanged, so the
        // envelope's own timeout keeps its adapter code instead of degrading
        // to the kernel's bare TimeoutException taxonomy.
        onTimeout: () => throw AppFailure.timeout(
          message: 'The platform call "$method" exceeded the timeout window.',
          code: 'timeout',
        ),
      ),
      context: context,
    );
    final Object? raw;
    switch (guarded) {
      case Ok(:final value):
        raw = value;
      case Err(:final failure):
        return Result.err(failure);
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

  /// Invokes the transport, normalizing a thrown transport error into its
  /// retryable [AppFailure] before the platform mapper sees it.
  ///
  /// The mapper is total, so anything this does not classify still reaches
  /// [ZfaPlatformFailureMapper] unchanged.
  Future<Object?> _invokeClassified(
    String method,
    Map<String, Object?> args,
  ) async {
    try {
      return await invoke(method, args);
    } on Object catch (error, stackTrace) {
      final classified = _transportClassifier.classify(error, stackTrace);
      if (classified != null) throw classified;
      rethrow;
    }
  }
}
