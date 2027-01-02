import 'package:test/test.dart';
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

void main() {
  test('REQ-04: contract token is the v1 token', () {
    expect(
      tesseractPlatformContractToken,
      'zuraffa_tesseract.platform_interface.v1',
    );
  });

  test('REQ-04: valid implementation token matches the contract token', () {
    expect(_ValidPlatformPort().verifyToken(), tesseractPlatformContractToken);
  });

  test('REQ-04: stale implementation token is detectable', () {
    expect(
      _StalePlatformPort().verifyToken(),
      isNot(tesseractPlatformContractToken),
    );
  });

  test('REQ-04: dispose completes cleanly and idempotently', () async {
    final port = _ValidPlatformPort();
    await port.dispose();
    await port.dispose();
    expect(port.disposed, isTrue);
  });
}
