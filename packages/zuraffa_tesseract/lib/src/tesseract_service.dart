import 'dart:typed_data';

import 'package:zuraffa_core/zuraffa_core.dart';

import 'tesseract_model.dart';
import 'tesseract_port.dart';
import 'tesseract_value.dart';

/// Facade over the [TesseractPort]: owns the loaded-model registry and turns
/// lifecycle mistakes (double load, recognize-before-load) into typed
/// failures before they reach the platform.
///
/// The port is constructor-injected; there is no service locator. Every
/// method takes the ambient [ZfaContext] and answers a typed [Result].
class TesseractService {
  final TesseractPort port;
  final Map<String, TesseractModel> _models = <String, TesseractModel>{};

  TesseractService({required this.port});

  /// The models currently held by this service.
  ///
  /// A trusted-boundary read: it takes the ambient [context] last and answers
  /// a typed [Result], so a cancelled context is a [CancelledFailure] instead
  /// of a value read after the caller was torn down.
  Future<Result<Set<String>, AppFailure>> loadedModels(
    ZfaContext context,
  ) async {
    final abort = context.abortFailure;
    if (abort != null) return Result.err(abort);
    return Ok<Set<String>, AppFailure>(Set<String>.unmodifiable(_models.keys));
  }

  Future<Result<bool, AppFailure>> supported(ZfaContext context) =>
      port.isSupported(context);

  /// Loads [id] into the registry.
  ///
  /// A double load is a `ConflictFailure` with code `already_loaded`. The
  /// kernel fixes [AppFailure.isRetryable] to `true` for `ConflictFailure`,
  /// but retrying this call cannot succeed until the caller unloads the
  /// model: branch on [AppFailure.code] (`already_loaded`), not on
  /// `isRetryable`.
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async {
    if (_models.containsKey(id)) {
      return Result.err(
        AppFailure.conflict(
          message: 'Model "$id" is already loaded — unload it first.',
          code: 'already_loaded',
        ),
      );
    }
    final result = await port.loadModel(id: id, bytes: bytes, context: context);
    switch (result) {
      case Ok(:final value):
        _models[id] = value;
        return result;
      case Err():
        return result;
    }
  }

  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) {
    final missing = _requireLoaded(modelId);
    if (missing != null) return Future.value(Result.err(missing));
    return port.recognize(modelId: modelId, request: request, context: context);
  }

  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async {
    final missing = _requireLoaded(id);
    if (missing != null) return Result.err(missing);
    final result = await port.unloadModel(id: id, context: context);
    if (result.isOk) _models.remove(id);
    return result;
  }

  AppFailure? _requireLoaded(String id) {
    if (_models.containsKey(id)) return null;
    return AppFailure.notFound(
      message: 'Model "$id" is not loaded — call loadModel() first.',
      code: 'not_loaded',
    );
  }
}

/// A port placeholder used when no platform adapter was injected: every
/// operation surfaces the typed `port_not_wired` failure instead of a null
/// dereference at resolve time.
class UnwiredTesseractPort extends TesseractPort {
  const UnwiredTesseractPort();

  /// Nothing to release: an unwired port holds no platform or model state.
  @override
  Future<void> dispose() async {}

  AppFailure get _unwired => AppFailure.policyDenied(
    message:
        'No TesseractPort was registered — wire the platform adapter '
        'for the running platform before resolving TesseractService.',
    code: 'port_not_wired',
  );

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      Result.err(_unwired);

  @override
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async => Result.err(_unwired);

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async => Result.err(_unwired);

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async => Result.err(_unwired);
}
