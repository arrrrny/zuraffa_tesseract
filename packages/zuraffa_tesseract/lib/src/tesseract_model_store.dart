import 'dart:typed_data';

/// Owns the traineddata bytes of every model loaded through an adapter
/// (zuraffa_tesseract#3).
///
/// `loadModel` used to validate the bytes and drop them, so a platform that
/// needs the traineddata later in the session had nothing to read. The store
/// is the fix: `loadModel` [retainOwned]s the pool's already-owned copy (or
/// [retain]s a defensive copy for external callers) keyed by model id,
/// `recognize` can read it back, and `unloadModel` [release]s it.
/// It is deliberately a plain value holder (no service locator): each port
/// owns its own instance.
class TesseractModelStore {
  final Map<String, Uint8List> _models = <String, Uint8List>{};

  /// How many models are currently persisted.
  int get length => _models.length;

  /// The ids of the persisted models.
  Iterable<String> get ids => _models.keys;

  /// Whether traineddata is persisted for [id].
  bool contains(String id) => _models.containsKey(id);

  /// The persisted traineddata for [id], or null when it was never retained
  /// or was already released.
  Uint8List? operator [](String id) => _models[id];

  /// Persists a defensive copy of [bytes] under [id] and answers the stored,
  /// unmodifiable view.
  Uint8List retain(String id, Uint8List bytes) {
    final stored = Uint8List.fromList(bytes).asUnmodifiableView();
    _models[id] = stored;
    return stored;
  }

  /// Persists [bytes] under [id] without copying it, answering the stored,
  /// unmodifiable view.
  ///
  /// This is the adopter variant for a buffer the caller already owns and
  /// will never touch again — the compute pool's result, whose copy was just
  /// made on the pool's isolate. [retain] stays the defensive-copy API for
  /// external callers.
  Uint8List retainOwned(String id, Uint8List bytes) {
    final stored = bytes.asUnmodifiableView();
    _models[id] = stored;
    return stored;
  }

  /// Drops the traineddata for [id], answering what was persisted (or null).
  Uint8List? release(String id) => _models.remove(id);

  /// Drops every persisted model.
  void clear() => _models.clear();
}
