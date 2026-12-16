import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

import 'linux_tesseract_channel.dart';

/// The Linux [TesseractPort] over the typed [LinuxTesseractChannel].
///
/// The native plugin resolves its tessdata directory itself (probing the
/// distro's install locations), so `loadModel` persists the traineddata in the
/// shared [TesseractModelStore] instead of discarding it (the defect the issue
/// reported at `linux_tesseract_port.dart:25-41`): the bytes stay readable for
/// the session and are released by `unloadModel` / `dispose`.
///
/// Recognition runs through a [ZfaComputePool]: the pure request encoding and
/// payload decoding are offloaded, while the channel call itself is context-
/// guarded at the platform boundary.
class LinuxTesseractPort with TesseractModelLifecycle {
  final LinuxTesseractChannel channel;

  @override
  final TesseractModelStore modelStore;

  @override
  final ZfaComputePool computePool;

  LinuxTesseractPort({
    required this.channel,
    this.computePool = const InlineComputePool(),
    TesseractModelStore? models,
  }) : modelStore = models ?? TesseractModelStore();

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async {
    final result = await channel.call(
      'isSupported',
      const <String, Object?>{},
      context: context,
    );
    return result.map((payload) => payload?['supported'] == true);
  }

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async {
    final unsupported = _rejectUnsupportedEngine(request);
    if (unsupported != null) return Result.err(unsupported);
    final encoded = await computePool
        .run<TesseractRequest, Map<String, Object?>>(
          request,
          (value) => value.encode(),
          context: context,
        );
    if (encoded case Err(:final failure)) return Result.err(failure);
    final result = await channel.call(
      'extractText',
      encoded.valueOrNull!,
      context: context,
    );
    if (result case Err(:final failure)) return Result.err(failure);
    final decoded = await computePool
        .run<Object?, Result<TesseractText, AppFailure>>(
          result.valueOrNull?['text'],
          TesseractText.decode,
          context: context,
        );
    return decoded.flatMap((inner) => inner);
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
}
