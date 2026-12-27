import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_linux/zuraffa_tesseract_linux.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(linuxTesseractMethodChannel, null);
  });

  test('REQ-07: Linux adapter offline verification', () async {
    final context = ZfaContext.root();
    expect(linuxTesseractMethodChannel.name, 'tesseract_ocr');

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          linuxTesseractMethodChannel,
          (MethodCall call) async => switch (call.method) {
            'isSupported' => <String, Object?>{'supported': true},
            'extractText' => <String, Object?>{'text': 'linux ocr text'},
            _ => null,
          },
        );

    final port = LinuxTesseractPort(channel: linuxTesseractChannel());
    expect(port.verifyToken(), tesseractPlatformContractToken);
    expect((await port.isSupported(context)).valueOrNull, isTrue);

    final loaded = await port.loadModel(
      id: 'eng',
      bytes: Uint8List.fromList(<int>[1, 2, 3]),
      context: context,
    );
    expect(loaded.valueOrNull, const TesseractModel(id: 'eng', byteLength: 3));

    final recognized = await port.recognize(
      modelId: 'eng',
      request: const TesseractRequest(image: '/tmp/linux.png'),
      context: context,
    );
    expect(recognized.valueOrNull?.text, 'linux ocr text');

    // Vision engine is rejected before touching the channel.
    final direct = LinuxTesseractPort(
      channel: LinuxTesseractChannel(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{
            'code': 'OCR_PROCESS_ERROR',
            'message': 'crashed',
          },
        },
      ),
    );
    expect(
      (await direct.recognize(
        modelId: 'eng',
        request: const TesseractRequest(
          image: '/tmp/linux.png',
          engine: TesseractEngine.vision,
        ),
        context: context,
      )).errorOrNull?.code,
      'unsupported_engine',
    );
    expect(
      (await direct.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/linux.png'),
        context: context,
      )).errorOrNull,
      isA<InterruptedFailure>().having(
        (f) => f.isRetryable,
        'isRetryable',
        isTrue,
      ),
    );

    expect((await port.unloadModel(id: 'eng', context: context)).isOk, isTrue);
    await port.dispose();
    await port.dispose();
    expect(port.modelStore.length, 0);

    stdout.writeln('[PASS] REQ-07 (linux): Linux adapter offline');
    stdout.writeln('ALL CHECKS PASSED');
  });
}
