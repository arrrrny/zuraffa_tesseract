import 'dart:typed_data';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

import 'linux_tesseract_channel.dart';

/// The Linux [TesseractPort] over the typed [LinuxTesseractChannel].
///
/// As on Darwin, `loadModel` is bookkeeping: the native plugin resolves its
/// tessdata directory itself (probing the distro's install locations), so the
/// model id is tracked here to keep the core's load/unload contract honest.
class LinuxTesseractPort implements TesseractPort {
  final LinuxTesseractChannel channel;

  const LinuxTesseractPort({required this.channel});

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
    final result = await channel.call('extractText', request.encode());
    return result.flatMap((payload) => TesseractText.decode(payload?['text']));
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
          'Linux.',
      code: 'unsupported_engine',
    );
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
