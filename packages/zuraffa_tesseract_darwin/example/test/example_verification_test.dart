import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_darwin/zuraffa_tesseract_darwin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(darwinTesseractMethodChannel, null);
  });

  test('REQ-06: Darwin SwiftyTesseract adapter offline verification', () async {
    final context = ZfaContext.root();
    expect(darwinTesseractMethodChannel.name, 'tesseract_ocr');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          darwinTesseractMethodChannel,
          (MethodCall call) async => switch (call.method) {
            'isSupported' => <String, Object?>{'supported': true},
            'extractText' => <String, Object?>{'text': 'darwin ocr text'},
            _ => null,
          },
        );

    final port = DarwinTesseractPort(channel: darwinTesseractChannel());
    expect(port.verifyToken(), tesseractPlatformContractToken);
    expect((await port.isSupported(context)).valueOrNull, isTrue);

    final loaded = await port.loadModel(
      id: 'eng',
      bytes: Uint8List.fromList(<int>[4, 5, 6]),
      context: context,
    );
    expect(loaded.valueOrNull, const TesseractModel(id: 'eng', byteLength: 3));
    expect(port.modelStore.contains('eng'), isTrue);

    final recognized = await port.recognize(
      modelId: 'eng',
      request: const TesseractRequest(image: '/tmp/darwin.png'),
      context: context,
    );
    expect(recognized.valueOrNull?.text, 'darwin ocr text');

    // Native error mapping (e.g., macOS rejecting Vision engine).
    final errPort = DarwinTesseractPort(
      channel: DarwinTesseractChannel(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{
            'code': 'UNSUPPORTED_ENGINE',
            'message': 'vision unavailable on macOS',
          },
        },
      ),
    );
    final errResult = await errPort.recognize(
      modelId: 'eng',
      request: const TesseractRequest(
        image: '/tmp/darwin.png',
        engine: TesseractEngine.vision,
      ),
      context: context,
    );
    expect(errResult.errorOrNull?.code, 'UNSUPPORTED_ENGINE');
    expect(errResult.errorOrNull?.isRetryable, isFalse);

    expect((await port.unloadModel(id: 'eng', context: context)).isOk, isTrue);
    await port.loadModel(
      id: 'tur',
      bytes: Uint8List.fromList(<int>[7, 8]),
      context: context,
    );
    await port.dispose();
    await port.dispose();
    expect(port.modelStore.length, 0);

    stdout.writeln('[PASS] REQ-06: Darwin SwiftyTesseract adapter offline');
    stdout.writeln('ALL CHECKS PASSED');
  });
}
