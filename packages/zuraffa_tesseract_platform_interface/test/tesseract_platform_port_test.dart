// The kernel-facing contract of the federated plugin (zuraffa_codegen#751,
// zuraffa_core#362): a platform implementation is a ZfaPlatformPort that can
// prove which contract it extends.
import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

/// A minimal implementation, the way an OS adapter or a fake provides one.
class _Port implements TesseractPlatformPort {
  int disposals = 0;

  @override
  String verifyToken() => tesseractPlatformContractToken;

  @override
  Future<void> dispose() async => disposals++;
}

void main() {
  group('TesseractPlatformPort', () {
    test('is the kernel platform-port contract', () {
      expect(_Port(), isA<ZfaPlatformPort>());
    });

    test('verifyToken answers the declared contract token', () {
      expect(_Port().verifyToken(), tesseractPlatformContractToken);
      expect(tesseractPlatformContractToken, isNotEmpty);
    });

    test('the kernel lifecycle disposes the implementation', () async {
      final port = _Port();

      await port.dispose();

      expect(port.disposals, 1);
    });
  });
}
