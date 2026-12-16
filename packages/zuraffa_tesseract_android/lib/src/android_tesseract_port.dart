import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

import 'android_tesseract_channel.dart';

/// The Android [TesseractPort] over the typed [AndroidTesseractChannel].
///
/// Tesseract4Android loads its language data from the app's assets, so the
/// traineddata bytes are persisted in the shared [TesseractModelStore] (and
/// released on unload/dispose) instead of being validated and dropped.
///
/// Recognition runs through a [ZfaComputePool]: the pure request encoding and
/// payload decoding are offloaded, while the channel call itself is context-
/// guarded at the platform boundary.
class AndroidTesseractPort with TesseractModelLifecycle {
  final AndroidTesseractChannel channel;

  @override
  final TesseractModelStore modelStore;

  @override
  final ZfaComputePool computePool;

  AndroidTesseractPort({
    required this.channel,
    this.computePool = const InlineComputePool(),
    TesseractModelStore? models,
  }) : modelStore = models ?? TesseractModelStore();

  /// The Java plugin exposes no `isSupported` method: Tesseract4Android is
  /// always present on a Flutter Android build, so support is unconditional
  /// and a missing traineddata surfaces at recognition time.
  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async {
    final abort = context.abortFailure;
    if (abort != null) return Result.err(abort);
    return const Ok<bool, AppFailure>(true);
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
    final text = await channel.callText(
      'extractText',
      encoded.valueOrNull!,
      context: context,
    );
    if (text case Err(:final failure)) return Result.err(failure);
    return computePool.run<String?, TesseractText>(
      text.valueOrNull,
      (value) => TesseractText(value ?? ''),
      context: context,
    );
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
}
