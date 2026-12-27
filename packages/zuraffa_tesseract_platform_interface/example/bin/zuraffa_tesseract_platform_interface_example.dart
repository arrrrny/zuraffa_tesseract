import 'dart:io';

import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

final class _ValidPlatformPort implements TesseractPlatformPort {
  bool disposed = false;

  @override
  String verifyToken() => tesseractPlatformContractToken;

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

final class _StalePlatformPort implements TesseractPlatformPort {
  @override
  String verifyToken() => 'zuraffa_tesseract.platform_interface.v0';

  @override
  Future<void> dispose() async {}
}

void _assert(bool condition, String message) {
  if (!condition) {
    stderr.writeln('[FAIL] REQ-04: $message');
    exitCode = 1;
    throw StateError(message);
  }
}

Future<void> main() async {
  final valid = _ValidPlatformPort();
  final stale = _StalePlatformPort();

  _assert(
    tesseractPlatformContractToken == 'zuraffa_tesseract.platform_interface.v1',
    'Unexpected contract token: $tesseractPlatformContractToken',
  );
  _assert(
    valid.verifyToken() == tesseractPlatformContractToken,
    'Valid implementation token must match contract token.',
  );
  _assert(
    stale.verifyToken() != tesseractPlatformContractToken,
    'Stale implementation token must be detectable.',
  );

  await valid.dispose();
  await valid.dispose();
  _assert(valid.disposed, 'dispose() must complete cleanly and idempotently.');

  stdout.writeln('[PASS] REQ-04: Platform contract & token verification');
  stdout.writeln('ALL CHECKS PASSED');
}
