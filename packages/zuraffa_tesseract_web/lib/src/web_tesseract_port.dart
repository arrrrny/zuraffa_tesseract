import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart';

import 'web_tesseract_channel.dart';

/// The web [TesseractPort] over the typed [WebTesseractChannel].
///
/// A browser has no method channel: the transport is the plugin's own JS
/// interop, injected as [WebTesseractChannel.invoke]. The traineddata bytes are
/// persisted in the shared [TesseractModelStore] (and released on
/// unload/dispose) instead of being validated and dropped.
///
/// Recognition runs through a [ZfaComputePool]: the pure request encoding and
/// payload decoding are offloaded, while the JS interop call itself is
/// context-guarded at the platform boundary.
class WebTesseractPort with TesseractModelLifecycle {
  final WebTesseractChannel channel;

  @override
  final TesseractModelStore modelStore;

  @override
  final ZfaComputePool computePool;

  WebTesseractPort({
    required this.channel,
    this.computePool = const InlineComputePool(),
    TesseractModelStore? models,
  }) : modelStore = models ?? TesseractModelStore();

  /// The web plugin has no `isSupported` method: support is a property of the
  /// page (WebAssembly + a reachable tesseract.js), so this reports the
  /// platform as available and lets the first recognition surface a real
  /// failure if the runtime cannot load the engine.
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
          'the web.',
      code: 'unsupported_engine',
    );
  }
}
