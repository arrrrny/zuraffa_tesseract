import 'dart:async';

import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

void main() {
  group('TesseractPlatformEnvelope', () {
    test('a successful call decodes the payload map', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (method, args) async => <String, Object?>{
          'text': 'hello',
          'count': 2,
        },
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.valueOrNull?['text'], 'hello');
      expect(result.valueOrNull?['count'], 2);
    });

    test('a null payload decodes as null, not a malformed response', () async {
      final envelope = TesseractPlatformEnvelope(invoke: (_, _) async => null);

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull, isNull);
    });

    test('a non-map payload is a malformed_response failure', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async => 'not a map',
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull?.code, 'malformed_response');
    });

    test('a native error map is normalized to a typed failure', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{'code': 'OCR_TIMEOUT', 'message': 'slow'},
        },
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(result.errorOrNull?.code, 'OCR_TIMEOUT');
      expect(result.errorOrNull?.message, 'slow');
    });

    test('the taxonomy hook can override the default mapping', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{'code': 'WEIRD', 'message': 'odd'},
        },
        mapNativeError: (code, message) =>
            AppFailure.policyDenied(message: message, code: code),
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<PolicyDeniedFailure>());
      expect(result.errorOrNull?.code, 'WEIRD');
    });

    test(
      'an unmapped native code falls through to the default mapping',
      () async {
        final envelope = TesseractPlatformEnvelope(
          invoke: (_, _) async => <String, Object?>{
            'error': <String, Object?>{'code': 'TESSDATA_NOT_FOUND'},
          },
          mapNativeError: (_, _) => null,
        );

        final result = await envelope.call(
          'extractText',
          const {},
          context: ZfaContext.root(),
        );

        expect(result.errorOrNull, isA<NotFoundFailure>());
        expect(result.errorOrNull?.code, 'TESSDATA_NOT_FOUND');
      },
    );

    test('a thrown transport error is a retryable network failure', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) => throw SocketException(),
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<NetworkFailure>());
      expect(result.errorOrNull?.isRetryable, isTrue);
    });

    test('a thrown channel error maps through the kernel taxonomy', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) => throw PlatformException(),
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull?.code, zfaPlatformChannelErrorCode);
      expect(result.errorOrNull?.isRetryable, isFalse);
    });

    test(
      'a thrown missing-plugin error is a not-found platform failure',
      () async {
        final envelope = TesseractPlatformEnvelope(
          invoke: (_, _) => throw MissingPluginException(),
        );

        final result = await envelope.call(
          'extractText',
          const {},
          context: ZfaContext.root(),
        );

        expect(result.errorOrNull, isA<NotFoundFailure>());
        expect(result.errorOrNull?.code, zfaPlatformMissingPluginCode);
      },
    );

    test(
      'a thrown programming error is a non-retryable native failure',
      () async {
        final envelope = TesseractPlatformEnvelope(
          invoke: (_, _) => throw StateError('messenger gone'),
        );

        final result = await envelope.call(
          'extractText',
          const {},
          context: ZfaContext.root(),
        );

        expect(result.errorOrNull, isA<UnexpectedFailure>());
        expect(result.errorOrNull?.code, zfaPlatformNativeErrorCode);
        expect(result.errorOrNull?.isRetryable, isFalse);
        expect(result.errorOrNull?.message, contains('messenger gone'));
      },
    );

    test('a payload with non-string keys is a malformed_response', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async => <Object?, Object?>{1: 'one'},
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull?.code, 'malformed_response');
      expect(result.errorOrNull?.isRetryable, isFalse);
    });

    test('a non-string native code is a malformed_response', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{'code': 42, 'message': 'bad code'},
        },
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull?.code, 'malformed_response');
    });

    test('a non-string native message is a malformed_response', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{'code': 'OCR_TIMEOUT', 'message': 7},
        },
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull?.code, 'malformed_response');
    });

    test('a call past the timeout is a retryable timeout', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) => Future<Object?>.delayed(
          const Duration(seconds: 5),
          () => <String, Object?>{'text': 'late'},
        ),
        timeout: const Duration(milliseconds: 50),
      );

      final result = await envelope.call(
        'extractText',
        const {},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(result.errorOrNull?.code, 'timeout');
      expect(result.errorOrNull?.isRetryable, isTrue);
    });
  });
}

/// Named exactly like Flutter's channel exceptions so the kernel's
/// runtime-type-name taxonomy recognizes them without a Flutter import.
class PlatformException implements Exception {}

class MissingPluginException implements Exception {}

class SocketException implements Exception {}
