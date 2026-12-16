import 'dart:typed_data';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

import 'tesseract_model_store.dart';

/// The traineddata lifecycle every platform adapter shares
/// (zuraffa_tesseract#3).
///
/// `loadModel` persists the bytes in the adapter's [modelStore] (a defensive,
/// unmodifiable copy) instead of validating and dropping them, `unloadModel`
/// releases them, and `dispose` drops whatever is left. The lifecycle is
/// context-aware: a done [ZfaContext] answers its abort failure before any
/// state changes.
///
/// The adapter supplies [modelStore] and [computePool] and implements the
/// channel-bound members ([TesseractPort.isSupported] and
/// [TesseractPort.recognize]).
mixin TesseractModelLifecycle implements TesseractPort {
  /// The traineddata this adapter persists between load and unload.
  TesseractModelStore get modelStore;

  /// The off-main-isolate seam the pure parts of the work run through.
  ZfaComputePool get computePool;

  @override
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async {
    final abort = context.abortFailure;
    if (abort != null) return Result.err(abort);
    if (bytes.isEmpty) {
      return Result.err(
        tesseractAppFailure(
          'empty_model',
          'A language model must carry at least one byte of traineddata.',
        ),
      );
    }
    // The copy is the pure part: for a multi-megabyte traineddata it runs on
    // the pool's isolate, and the store keeps the result.
    final copied = await computePool.run<Uint8List, Uint8List>(
      bytes,
      Uint8List.fromList,
      context: context,
    );
    switch (copied) {
      case Ok(:final value):
        modelStore.retain(id, value);
        return Ok<TesseractModel, AppFailure>(
          TesseractModel(id: id, byteLength: value.lengthInBytes),
        );
      case Err(:final failure):
        return Result.err(failure);
    }
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async {
    final abort = context.abortFailure;
    if (abort != null) return Result.err(abort);
    modelStore.release(id);
    return const Ok<void, AppFailure>(null);
  }

  /// Drops every persisted model. Idempotent, and never throws: the kernel
  /// calls it from a test teardown and from a profile switch.
  @override
  Future<void> dispose() async {
    modelStore.clear();
  }
}
