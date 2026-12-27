import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_android/zuraffa_tesseract_android.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(androidTesseractMethodChannel, null);
  });

  test(
    'REQ-05: Android Tesseract4Android adapter offline verification',
    () async {
      final context = ZfaContext.root();
      expect(androidTesseractMethodChannel.name, 'tesseract_ocr');

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(androidTesseractMethodChannel, (
            MethodCall call,
          ) async {
            if (call.method == 'extractText') {
              return 'android bare string result';
            }
            return null;
          });

      final channelPort = AndroidTesseractPort(
        channel: androidTesseractChannel(),
      );
      expect(channelPort.verifyToken(), tesseractPlatformContractToken);
      expect((await channelPort.isSupported(context)).valueOrNull, isTrue);

      final loaded = await channelPort.loadModel(
        id: 'eng',
        bytes: Uint8List.fromList(<int>[1, 2, 3]),
        context: context,
      );
      expect(
        loaded.valueOrNull,
        const TesseractModel(id: 'eng', byteLength: 3),
      );

      final bareText = await channelPort.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/android.png'),
        context: context,
      );
      expect(bareText.valueOrNull?.text, 'android bare string result');

      // Cancelled context short-circuits before channel invoke.
      final cancelled = ZfaContext.root(
        cancellation: CancellationToken()..cancel(),
      );
      expect(
        (await channelPort.isSupported(cancelled)).errorOrNull,
        isA<CancelledFailure>(),
      );
      expect(
        (await channelPort.recognize(
          modelId: 'eng',
          request: const TesseractRequest(image: '/tmp/android.png'),
          context: cancelled,
        )).errorOrNull,
        isA<CancelledFailure>(),
      );

      // Vision engine is rejected before touching the channel.
      var visionCalls = 0;
      final directPort = AndroidTesseractPort(
        channel: AndroidTesseractChannel(
          invoke: (_, _) async {
            visionCalls++;
            return 'unexpected';
          },
        ),
      );
      expect(
        (await directPort.recognize(
          modelId: 'eng',
          request: const TesseractRequest(
            image: '/tmp/android.png',
            engine: TesseractEngine.vision,
          ),
          context: context,
        )).errorOrNull?.code,
        'unsupported_engine',
      );
      expect(visionCalls, 0);

      // Battle-test probe: unexpected integer return maps to typed failure.
      final intPort = AndroidTesseractPort(
        channel: AndroidTesseractChannel(invoke: (_, _) async => 999),
      );
      expect(
        (await intPort.recognize(
          modelId: 'eng',
          request: const TesseractRequest(image: '/tmp/android.png'),
          context: context,
        )).errorOrNull?.code,
        'malformed_response',
      );

      // Native error envelope mapping.
      final errPort = AndroidTesseractPort(
        channel: AndroidTesseractChannel(
          invoke: (_, _) async => <String, Object?>{
            'error': <String, Object?>{
              'code': 'OCR_TIMEOUT',
              'message': 'timed out',
            },
          },
        ),
      );
      expect(
        (await errPort.recognize(
          modelId: 'eng',
          request: const TesseractRequest(image: '/tmp/android.png'),
          context: context,
        )).errorOrNull,
        isA<TimeoutFailure>(),
      );

      expect(
        (await channelPort.unloadModel(id: 'eng', context: context)).isOk,
        isTrue,
      );
      await channelPort.dispose();
      await channelPort.dispose();
      expect(channelPort.modelStore.length, 0);

      stdout.writeln(
        '[PASS] REQ-05: Android Tesseract4Android adapter offline',
      );
      stdout.writeln('ALL CHECKS PASSED');
    },
  );
}
