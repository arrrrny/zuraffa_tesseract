import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

import 'darwin_tesseract_channel.dart';

/// The Darwin [TesseractPort] over the typed [DarwinTesseractChannel].
///
/// The native plugin exposes `extractText` as its recognition entry point; the
/// `.traineddata` bytes a caller loads are persisted in the shared
/// [TesseractModelStore] (and released on unload/dispose) instead of being
/// validated and dropped.
///
/// Recognition runs through a [ZfaComputePool]: the pure request encoding and
/// payload decoding are offloaded, while the channel call itself is context-
/// guarded at the platform boundary.
class DarwinTesseractPort with TesseractModelLifecycle {
  final DarwinTesseractChannel channel;

  @override
  final TesseractModelStore modelStore;

  @override
  final ZfaComputePool computePool;

  DarwinTesseractPort({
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
    // Vision is allowed here but only on iOS. One plugin serves both
    // platforms (`sharedDarwinSource`), so the split is made natively: the
    // Swift side returns `UNSUPPORTED_ENGINE` on macOS, which normalizes to a
    // typed non-retryable failure.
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
}
