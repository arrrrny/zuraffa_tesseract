import 'dart:typed_data';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

import 'web_tesseract_channel.dart';

/// The web [TesseractPort] over the typed [WebTesseractChannel].
///
/// A browser has no method channel: the transport is the plugin's own JS
/// interop, injected as [WebTesseractChannel.invoke]. As on the other
/// platforms, `loadModel` is bookkeeping — the plugin resolves the bundled
/// `.traineddata` assets and the CDN-hosted tesseract.js itself.
class WebTesseractPort implements TesseractPort {
  final WebTesseractChannel channel;

  const WebTesseractPort({required this.channel});

  /// The web plugin has no `isSupported` method: support is a property of the
  /// page (WebAssembly + a reachable tesseract.js), so this reports the
  /// platform as available and lets the first recognition surface a real
  /// failure if the runtime cannot load the engine.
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
          'the web.',
      code: 'unsupported_engine',
    );
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async {
    // Nothing to release: the plugin terminates its worker per recognition.
    return const Ok<void, AppFailure>(null);
  }
}
