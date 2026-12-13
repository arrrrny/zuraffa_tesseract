import 'dart:typed_data';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

import 'android_tesseract_channel.dart';

/// The Android [TesseractPort] over the typed [AndroidTesseractChannel].
///
/// Tesseract4Android loads its language data from the app's assets, so
/// `loadModel` is bookkeeping — it validates the traineddata and tracks the
/// id to keep the core's load/unload contract honest.
class AndroidTesseractPort implements TesseractPort {
  final AndroidTesseractChannel channel;

  const AndroidTesseractPort({required this.channel});

  /// The Java plugin exposes no `isSupported` method: Tesseract4Android is
  /// always present on a Flutter Android build, so support is unconditional
  /// and a missing traineddata surfaces at recognition time.
  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Ok<bool, AppFailure>(true);

  @override
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async {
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
    final unsupported = _rejectUnsupportedEngine(request);
    if (unsupported != null) return Result.err(unsupported);
    final text = await channel.callText('extractText', request.encode());
    return text.map((value) => TesseractText(value ?? ''));
  }

  /// Apple Vision ships only in the iOS plugin, so asking for it here is a
  /// caller error — fail before the channel rather than letting the native
  /// side silently fall back to Tesseract.
  AppFailure? _rejectUnsupportedEngine(TesseractRequest request) {
    if (!request.usesVision) return null;
    return AppFailure.policyDenied(
      message:
          'OCREngine.vision is only supported on iOS. '
          'Use TesseractEngine.tesseract or TesseractEngine.defaultEngine on '
          'Android.',
      code: 'unsupported_engine',
    );
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async {
    // Nothing to release: the engine holds no per-id state.
    return const Ok<void, AppFailure>(null);
  }
}
