// The shared traineddata lifecycle every platform adapter inherits
// (zuraffa_tesseract#3): bytes are persisted, released and context-aware.
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

void main() {
  group('TesseractModelLifecycle', () {
    test(
      'loadModel persists the traineddata and unloadModel releases it',
      () async {
        final adapter = _Adapter(_RecordingPool());
        final context = ZfaContext.root();

        final loaded = await adapter.loadModel(
          id: 'eng',
          bytes: Uint8List.fromList(<int>[1, 2, 3]),
          context: context,
        );

        expect(loaded.isOk, isTrue);
        expect(loaded.valueOrNull?.byteLength, 3);
        expect(adapter.modelStore.contains('eng'), isTrue);

        await adapter.unloadModel(id: 'eng', context: context);

        expect(adapter.modelStore.contains('eng'), isFalse);
      },
    );

    test(
      'the pure work runs through the compute pool with the context',
      () async {
        final pool = _RecordingPool();
        final adapter = _Adapter(pool);
        final context = ZfaContext.root();

        await adapter.loadModel(
          id: 'eng',
          bytes: Uint8List.fromList(<int>[1]),
          context: context,
        );

        expect(pool.contexts, isNotEmpty);
        expect(pool.contexts.every((seen) => identical(seen, context)), isTrue);
      },
    );

    test('a cancelled context never persists a model', () async {
      final adapter = _Adapter(_RecordingPool());
      final cancellation = CancellationToken();
      final context = ZfaContext.root(cancellation: cancellation);
      cancellation.cancel();

      final loaded = await adapter.loadModel(
        id: 'eng',
        bytes: Uint8List.fromList(<int>[1]),
        context: context,
      );

      expect(loaded.errorOrNull, isA<CancelledFailure>());
      expect(adapter.modelStore.contains('eng'), isFalse);
    });

    test(
      'a cancellation while the copy is in flight still does not persist it',
      () async {
        final cancellation = CancellationToken();
        final adapter = _Adapter(_LatePool(cancellation));
        final context = ZfaContext.root(cancellation: cancellation);

        final loaded = await adapter.loadModel(
          id: 'eng',
          bytes: Uint8List.fromList(<int>[1]),
          context: context,
        );

        expect(loaded.errorOrNull, isA<CancelledFailure>());
        expect(adapter.modelStore.contains('eng'), isFalse);
      },
    );

    test('dispose clears every persisted model and is idempotent', () async {
      final adapter = _Adapter(_RecordingPool());
      final context = ZfaContext.root();
      await adapter.loadModel(
        id: 'eng',
        bytes: Uint8List.fromList(<int>[1]),
        context: context,
      );
      await adapter.loadModel(
        id: 'tur',
        bytes: Uint8List.fromList(<int>[2]),
        context: context,
      );

      await adapter.dispose();
      await adapter.dispose();

      expect(adapter.modelStore.length, 0);
    });
  });
}

/// A compute pool that records the contexts it was handed and runs inline.
class _RecordingPool implements ZfaComputePool {
  final List<ZfaContext?> contexts = <ZfaContext?>[];

  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async {
    contexts.add(context);
    final failure = context?.abortFailure;
    if (failure != null) return Err<O, AppFailure>(failure);
    return Ok<O, AppFailure>(work(input));
  }
}

/// A compute pool that observes the context only at entry (like
/// [InlineComputePool]) and answers Ok even when the context is cancelled
/// while the work is in flight.
class _LatePool implements ZfaComputePool {
  _LatePool(this.cancellation);

  final CancellationToken cancellation;

  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async {
    cancellation.cancel();
    return Ok<O, AppFailure>(work(input));
  }
}

/// The smallest adapter: the lifecycle mixin plus the channel-bound members.
class _Adapter with TesseractModelLifecycle {
  @override
  final TesseractModelStore modelStore = TesseractModelStore();

  @override
  final ZfaComputePool computePool;

  _Adapter(this.computePool);

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Ok<bool, AppFailure>(true);

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async => const Ok<TesseractText, AppFailure>(TesseractText(''));
}
