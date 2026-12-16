// Adapter tests over a fake injected channel (success, taxonomy, timeout,
// engine gate) — no platform required.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_darwin/zuraffa_tesseract_darwin.dart';

void main() {
  final context = ZfaContext.root();

  group('DarwinTesseractAdapter', () {
    test('isSupported decodes the native payload', () async {
      final channel = DarwinTesseractChannel(
        invoke: (_, _) async => <String, Object?>{'supported': true},
      );
      final port = DarwinTesseractPort(channel: channel);

      final result = await port.isSupported(context);

      expect(result.valueOrNull, isTrue);
    });

    test('recognize decodes the extracted text', () async {
      final channel = DarwinTesseractChannel(
        invoke: (method, args) async {
          expect(method, 'extractText');
          expect(args['imagePath'], '/tmp/shot.png');
          expect(args['language'], 'eng');
          return <String, Object?>{'text': 'hello world'};
        },
      );
      final port = DarwinTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.valueOrNull?.text, 'hello world');
      expect(result.valueOrNull?.isEmpty, isFalse);
    });

    test('a null text payload decodes as empty, not an error', () async {
      final channel = DarwinTesseractChannel(
        invoke: (_, _) async => <String, Object?>{},
      );
      final port = DarwinTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/blank.png'),
        context: context,
      );

      expect(result.valueOrNull?.isEmpty, isTrue);
    });

    test(
      'loadModel rejects empty traineddata before touching the channel',
      () async {
        var calls = 0;
        final channel = DarwinTesseractChannel(
          invoke: (_, _) async {
            calls++;
            return <String, Object?>{};
          },
        );
        final port = DarwinTesseractPort(channel: channel);

        final result = await port.loadModel(
          id: 'eng',
          bytes: Uint8List(0),
          context: context,
        );

        expect(result.errorOrNull?.code, 'empty_model');
        expect(calls, 0);
      },
    );

    test('native error payloads surface as typed failures', () async {
      final channel = DarwinTesseractChannel(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{
            'code': 'TESSDATA_NOT_FOUND',
            'message': 'no eng.traineddata',
          },
        },
      );
      final port = DarwinTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull, isA<NotFoundFailure>());
      expect(result.errorOrNull?.code, 'TESSDATA_NOT_FOUND');
    });

    test('a recoverable native code maps to a retryable failure', () async {
      final channel = DarwinTesseractChannel(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{'code': 'OCR_TIMEOUT', 'message': 'slow'},
        },
      );
      final port = DarwinTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(result.errorOrNull?.isRetryable, isTrue);
    });

    test('a recognition past the timeout is a recoverable timeout', () async {
      final channel = DarwinTesseractChannel(
        invoke: (_, _) => Future<Object?>.delayed(
          const Duration(seconds: 5),
          () => <String, Object?>{'text': 'late'},
        ),
        timeout: const Duration(milliseconds: 50),
      );
      final port = DarwinTesseractPort(channel: channel);

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(result.errorOrNull?.code, 'timeout');
    });

    test('a failing compute pool short-circuits recognize', () async {
      var calls = 0;
      final channel = DarwinTesseractChannel(
        invoke: (_, _) async {
          calls++;
          return <String, Object?>{};
        },
      );
      final port = DarwinTesseractPort(
        channel: channel,
        computePool: _FailingPool(),
      );

      final result = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull?.code, 'pool_failed');
      expect(calls, 0, reason: 'the channel is never reached');
    });
  });
}

/// A compute pool that always fails, so `recognize`'s short-circuit is
/// exercised before the channel is touched.
class _FailingPool implements ZfaComputePool {
  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async => Err<O, AppFailure>(
    AppFailure.unexpected(message: 'pool failed', code: 'pool_failed'),
  );
}
