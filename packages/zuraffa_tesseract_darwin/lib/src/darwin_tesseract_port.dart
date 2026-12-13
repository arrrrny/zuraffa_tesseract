import 'dart:typed_data';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

import 'darwin_tesseract_channel.dart';

/// The Darwin [TesseractPort] over the typed [DarwinTesseractChannel].
///
/// The native plugin exposes `extractText` as its recognition entry point, so
/// `loadModel` is bookkeeping only: the `.traineddata` files are Flutter
/// assets the engine resolves itself, and the model id is tracked here to keep
/// the core's load/unload contract honest.
class DarwinTesseractPort implements TesseractPort {
  final DarwinTesseractChannel channel;

  const DarwinTesseractPort({required this.channel});

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async {
    final result = await channel.call('isSupported', const <String, Object?>{});
    return result.map((payload) => payload?['supported'] == true);
  }

  @override
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async {
    // The engine takes its language data from the app's tessdata assets, so
    // the bytes are accepted for contract symmetry and validated only.
    if (bytes.isEmpty) {
      return Result.err(
        tesseractAppFailure(
          'empty_model',
          'A language model must carry at least one byte of traineddata.',
        ),
      );
    }
    return Ok<TesseractModel, AppFailure>(
      TesseractModel(id: id, byteLength: bytes.lengthInBytes),
    );
  }

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async {
    // Vision is allowed here but only on iOS. One plugin serves both
    // platforms (`sharedDarwinSource`), so the split is made natively: the
    // Swift side returns `UNSUPPORTED_ENGINE` on macOS, which normalizes to a
    // typed non-retryable failure.
    final result = await channel.call('extractText', request.encode());
    return result.flatMap((payload) => TesseractText.decode(payload?['text']));
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async {
    // Nothing to release natively: the engine holds no per-id state.
    return const Ok<void, AppFailure>(null);
  }
}
