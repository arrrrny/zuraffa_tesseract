// The ZfaContext enforcement and traineddata persistence contracts of the
// shared platform-interface machinery (zuraffa_core#362, #349).
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

void main() {
  group('TesseractPlatformEnvelope under ZfaContext', () {
    test('a cancelled context never reaches the transport', () async {
      var calls = 0;
      final cancellation = CancellationToken();
      final context = ZfaContext.root(cancellation: cancellation);
      cancellation.cancel();
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async {
          calls++;
          return <String, Object?>{'text': 'x'};
        },
      );

      final result = await envelope.call(
        'extractText',
        const <String, Object?>{},
        context: context,
      );

      expect(calls, 0);
      expect(result.errorOrNull, isA<CancelledFailure>());
    });

    test('an expired deadline fails before the transport', () async {
      var calls = 0;
      final context = ZfaContext.root(
        deadline: DateTime.now().subtract(const Duration(seconds: 1)),
      );
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async {
          calls++;
          return null;
        },
      );

      final result = await envelope.call(
        'extractText',
        const <String, Object?>{},
        context: context,
      );

      expect(calls, 0);
      expect(result.errorOrNull, isA<TimeoutFailure>());
    });

    test(
      'a call that completes after cancellation answers the abort failure',
      () async {
        final cancellation = CancellationToken();
        final context = ZfaContext.root(cancellation: cancellation);
        final envelope = TesseractPlatformEnvelope(
          invoke: (_, _) async {
            cancellation.cancel();
            return <String, Object?>{'text': 'late'};
          },
        );

        final result = await envelope.call(
          'extractText',
          const <String, Object?>{},
          context: context,
        );

        expect(result.isOk, isFalse);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('a thrown channel error maps through the kernel taxonomy', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) => throw PlatformException(),
      );

      final result = await envelope.call(
        'extractText',
        const <String, Object?>{},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<UnexpectedFailure>());
      expect(result.errorOrNull?.code, zfaPlatformChannelErrorCode);
    });

    test('a thrown missing-plugin error is a not-found failure', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) => throw MissingPluginException(),
      );

      final result = await envelope.call(
        'extractText',
        const <String, Object?>{},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<NotFoundFailure>());
      expect(result.errorOrNull?.code, zfaPlatformMissingPluginCode);
    });

    test('a native error payload keeps the adapter taxonomy', () async {
      final envelope = TesseractPlatformEnvelope(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{'code': 'OCR_TIMEOUT', 'message': 'slow'},
        },
      );

      final result = await envelope.call(
        'extractText',
        const <String, Object?>{},
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(result.errorOrNull?.code, 'OCR_TIMEOUT');
    });
  });

  group('TesseractModelStore', () {
    test('retain persists a defensive copy keyed by id', () {
      final store = TesseractModelStore();
      final bytes = Uint8List.fromList(<int>[1, 2, 3]);

      store.retain('eng', bytes);
      bytes[0] = 99;

      expect(store['eng'], orderedEquals(<int>[1, 2, 3]));
      expect(store.contains('eng'), isTrue);
      expect(store.length, 1);
    });

    test('retainOwned adopts the buffer without copying it', () {
      final store = TesseractModelStore();
      final bytes = Uint8List.fromList(<int>[1, 2, 3]);

      final stored = store.retainOwned('eng', bytes);
      bytes[0] = 99;

      expect(stored, orderedEquals(<int>[99, 2, 3]));
      expect(store['eng'], orderedEquals(<int>[99, 2, 3]));
      expect(() => stored[0] = 7, throwsUnsupportedError);
    });

    test('release drops the persisted traineddata', () {
      final store = TesseractModelStore();
      store.retain('eng', Uint8List.fromList(<int>[1]));

      expect(store.release('eng'), isNotNull);
      expect(store.contains('eng'), isFalse);
      expect(store.release('eng'), isNull);
    });

    test('persisted bytes are an unmodifiable view', () {
      final store = TesseractModelStore();
      store.retain('eng', Uint8List.fromList(<int>[1, 2]));

      expect(() => store['eng']![0] = 9, throwsUnsupportedError);
    });
  });
}

/// Named exactly like Flutter's channel exceptions so the kernel's
/// runtime-type-name taxonomy recognizes them without a Flutter import.
class PlatformException implements Exception {}

class MissingPluginException implements Exception {}
