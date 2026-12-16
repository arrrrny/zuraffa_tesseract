import 'dart:typed_data';

import 'package:zuraffa_core/zuraffa_core.dart';

import 'tesseract_model.dart';
import 'tesseract_value.dart';

/// The platform-neutral capability port every adapter implements.
///
/// Every method takes the ambient [ZfaContext] as its trailing argument and
/// answers a typed [Result] — a raw exception never crosses the boundary.
/// The transport is injected behind the adapter's channel, so tests run
/// offline with fake channels.
///
/// It is also a [ZfaPlatformPort]: an adapter holds native or JS resources and
/// the learned traineddata, so it answers the kernel's one lifecycle member,
/// [dispose], which `TesseractModule.stop()` drives (zuraffa_core#362).
abstract class TesseractPort implements ZfaPlatformPort {
  const TesseractPort();

  /// Whether the host platform can run OCR at all.
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context);

  /// Loads the language model [bytes] and binds it to [id].
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  });

  /// Runs OCR for [request] against the model bound to [modelId].
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  });

  /// Releases the model bound to [id].
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  });
}
