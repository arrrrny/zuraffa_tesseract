import 'package:zuraffa_core/zuraffa_core.dart';

/// Maps a transport / native error code onto the kernel's typed failure
/// vocabulary.
///
/// The original code is preserved in [AppFailure.code] so an adapter's
/// taxonomy stays observable after normalization. Variants are chosen by
/// what the code means: a timeout or a crashed engine process is retryable,
/// a missing resource is not, a rejected permission is a policy decision,
/// and an unknown code is an [UnexpectedFailure] rather than a silently
/// swallowed error.
AppFailure tesseractAppFailure(String code, String message) {
  final normalized = code.toLowerCase();
  if (normalized.contains('timeout')) {
    return AppFailure.timeout(message: message, code: code);
  }
  if (normalized.contains('process')) {
    // `OCR_PROCESS_ERROR` meant "the engine process died mid-recognition" and
    // was in every adapter's old `recoverableCodes`: the same call may succeed
    // on a retry. [AppFailure.interrupted] is the kernel's retryable
    // "worker torn down" variant, so parity is preserved. Deliberately not
    // matching `engine`: `UNSUPPORTED_ENGINE` is a caller error, not a retry.
    return AppFailure.interrupted(message: message, code: code);
  }
  if (normalized.contains('permission') || normalized.contains('denied')) {
    return AppFailure.policyDenied(message: message, code: code);
  }
  if (normalized.contains('not_found') || normalized.contains('notfound')) {
    return AppFailure.notFound(message: message, code: code);
  }
  if (normalized.contains('auth')) {
    return AppFailure.unauthenticated(message: message, code: code);
  }
  if (normalized.contains('network') ||
      normalized.contains('socket') ||
      normalized.contains('connect')) {
    return AppFailure.network(
      message: message,
      code: code,
      reason: NetworkFailureReason.unknown,
      vendorCode: code,
    );
  }
  return AppFailure.unexpected(message: message, code: code);
}
