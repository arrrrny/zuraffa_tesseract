// The module owns the platform contract's lifecycle (zuraffa_core#362,
// zuraffa_codegen#751): start builds the facade, stop releases the injected
// port exactly once, and the port itself is a kernel ZfaPlatformPort.
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

void main() {
  group('TesseractModule lifecycle', () {
    test('stop disposes the injected platform port exactly once', () async {
      final port = _DisposablePort();
      final module = TesseractModule(port: port);
      final context = ZfaContext.root();

      await module.start(context);
      await module.stop();
      await module.stop();

      expect(port.disposals, 1);
      expect(module.service, isNull);
    });

    test('the port contract is the kernel platform-port contract', () {
      expect(const UnwiredTesseractPort(), isA<ZfaPlatformPort>());
    });
  });
}

/// A port that records how many times its platform lifecycle ran.
class _DisposablePort implements TesseractPort {
  int disposals = 0;

  @override
  Future<void> dispose() async => disposals++;

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Ok<bool, AppFailure>(true);

  @override
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async => Ok<TesseractModel, AppFailure>(
    TesseractModel(id: id, byteLength: bytes.lengthInBytes),
  );

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async => const Ok<TesseractText, AppFailure>(TesseractText(''));

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async => const Ok<void, AppFailure>(null);
}
