// Adapter tests over a fake injected channel (success, empty result,
// taxonomy, timeout, engine gate) — no platform required.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_android/zuraffa_tesseract_android.dart';

void main() {
  final context = ZfaContext.root();

  group('AndroidTesseractAdapter', () {
    test('recognize decodes the extracted text', () async {
      final channel = AndroidTesseractChannel(
        invoke: (method, args) async {
          expect(method, 'extractText');
          expect(args['imagePath'], '/tmp/shot.png');
          expect(args['language'], 'eng');
          return 'hello world';
        },
      );
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.valueOrNull?.text, 'hello world');
      expect(result.valueOrNull?.isEmpty, isFalse);
    });

    test('an empty result decodes as empty, not an error', () async {
      final channel = AndroidTesseractChannel(invoke: (_, __) async => '');
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/blank.png'),
        context: context,
      );

      expect(result.valueOrNull?.isEmpty, isTrue);
    });

    test('a null payload decodes as empty, not a malformed response', () async {
      final channel = AndroidTesseractChannel(invoke: (_, __) async => null);
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/blank.png'),
        context: context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.isEmpty, isTrue);
    });

    test(
      'loadModel rejects empty traineddata before touching the channel',
      () async {
        var calls = 0;
        final channel = AndroidTesseractChannel(
          invoke: (_, __) async {
            calls++;
            return '';
          },
        );
        final port = AndroidTesseractPort(channel: channel);

        final result = await port.loadModel(
          id: 'eng',
          bytes: Uint8List(0),
          context: context,
        );

        expect(result.errorOrNull?.code, 'empty_model');
        expect(calls, 0);
      },
    );

    test('a non-string text payload is a typed malformed_value', () async {
      final channel = AndroidTesseractChannel(
        invoke: (_, __) async => <String, Object?>{'text': 42},
      );
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull?.code, 'malformed_value');
    });

    test('native error payloads surface as typed failures', () async {
      final channel = AndroidTesseractChannel(
        invoke: (_, __) async {
          return <String, Object?>{
            'error': <String, Object?>{
              'code': 'TESSDATA_NOT_FOUND',
              'message': 'no eng.traineddata',
            },
          };
        },
      );
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull, isA<NotFoundFailure>());
      expect(result.errorOrNull?.code, 'TESSDATA_NOT_FOUND');
    });

    test('a recoverable native code maps to a retryable failure', () async {
      final channel = AndroidTesseractChannel(
        invoke: (_, __) async {
          return <String, Object?>{
            'error': <String, Object?>{
              'code': 'OCR_TIMEOUT',
              'message': 'slow',
            },
          };
        },
      );
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(result.errorOrNull?.isRetryable, isTrue);
    });

    test('a recognition past the timeout is a recoverable timeout', () async {
      final channel = AndroidTesseractChannel(
        invoke: (_, __) =>
            Future<String>.delayed(const Duration(seconds: 5), () => 'late'),
        timeout: const Duration(milliseconds: 50),
      );
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(result.errorOrNull?.code, 'timeout');
    });

    test('vision is rejected before the transport is touched', () async {
      var calls = 0;
      final channel = AndroidTesseractChannel(
        invoke: (_, __) async {
          calls++;
          return 'should not run';
        },
      );
      final port = AndroidTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(
          image: '/tmp/a.png',
          engine: TesseractEngine.vision,
        ),
        context: context,
      );

      expect(result.errorOrNull, isA<PolicyDeniedFailure>());
      expect(result.errorOrNull?.code, 'unsupported_engine');
      expect(calls, 0, reason: 'the native side never sees a vision request');
    });

    test('the selected engine reaches the channel', () async {
      String? seen;
      final channel = AndroidTesseractChannel(
        invoke: (_, args) async {
          seen = args['engine'] as String?;
          return 'ok';
        },
      );
      final port = AndroidTesseractPort(channel: channel);

      await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(
          image: '/tmp/a.png',
          engine: TesseractEngine.tesseract,
        ),
        context: context,
      );

      expect(seen, 'tesseract');
    });
  });
}
