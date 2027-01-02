// dart format width=80
part of 'tesseract_model.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class TesseractModel
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const TesseractModel({required this.id, required this.byteLength});

  const TesseractModel.fromTrusted({
    required this.id,
    required this.byteLength,
  });

  final String id;

  final int byteLength;

  static const TesseractModelLenses lenses = TesseractModelLenses();

  static const ZorphyValueDescriptor<TesseractModel> descriptor =
      _TesseractModelDescriptor._();

  static const String idPointer = '/id';

  static const String byteLengthPointer = '/byteLength';

  TesseractModelCopyWith get copyWith => _TesseractModelCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TesseractModel &&
        this.id == other.id &&
        this.byteLength == other.byteLength;
  }

  @override
  int get hashCode => Object.hashAll([id, byteLength]);

  @override
  String toString() => 'TesseractModel(id: ${id}, byteLength: ${byteLength})';

  static ZorphyBoundaryResult<TesseractModel> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<TesseractModel>(
        targetType: 'TesseractModel',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'id', 'byteLength'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_byteLength = rawMap['byteLength'];
    final int? _byteLength = _boundaryAs<int>(
      raw_byteLength,
      byteLengthPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<TesseractModel>(
        targetType: 'TesseractModel',
        violations: violations,
      );
    }
    return BoundaryOk<TesseractModel>(
      TesseractModel.fromTrusted(id: _id!, byteLength: _byteLength!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TesseractModel',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['byteLength'] = this.byteLength;
    return map;
  }

  static ZorphyBoundaryResult<TesseractModel> fromJson(
    Map<String, dynamic> json,
  ) {
    return TesseractModel.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TesseractModel].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TesseractModel, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<TesseractModel, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      byteLengthPointer => ZorphyLens<TesseractModel, Object?>(
        path: byteLengthPointer,
        get: (root) => root.byteLength,
        set: (root, value) => root.copyWith(byteLength: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class TesseractModelCopyWith {
  TesseractModel call({String? id, int? byteLength});
}

final class _TesseractModelCopyWith implements TesseractModelCopyWith {
  const _TesseractModelCopyWith(this._value);

  final TesseractModel _value;

  @override
  TesseractModel call({Object? id, Object? byteLength}) {
    _value;
    return TesseractModel.fromTrusted(
      id: id == null ? _value.id : id as String,
      byteLength: byteLength == null ? _value.byteLength : byteLength as int,
    );
  }
}

class TesseractModelMockData {
  TesseractModelMockData._();

  static TesseractModel single({int seed = 0, int depth = 0}) {
    return TesseractModel.fromTrusted(
      id: 'id-${seed}',
      byteLength: seed % 97 + 566,
    );
  }

  static TesseractModel? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TesseractModel> list({int count = 10}) {
    return List<TesseractModel>.generate(count, (index) => single(seed: index));
  }
}

class TesseractModelWireFixtures {
  TesseractModelWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TesseractModelMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('byteLength'));
    maps.add(Map<String, Object?>.of(base)..['byteLength'] = 'not-an-int');
    return maps;
  }
}

final class TesseractRequest
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const TesseractRequest({
    required this.image,
    this.language = 'eng',
    this.engine = TesseractEngine.defaultEngine,
    this.options = const <String, String>{},
    this.tessDataPath,
  });

  TesseractRequest.fromTrusted({
    required this.image,
    this.language = 'eng',
    this.engine = TesseractEngine.defaultEngine,
    Map<String, String> options = const <String, String>{},
    this.tessDataPath,
  }) : options = Map<String, String>.unmodifiable(options);

  final String image;

  final String language;

  final TesseractEngine engine;

  final Map<String, String> options;

  final String? tessDataPath;

  static const TesseractRequestLenses lenses = TesseractRequestLenses();

  static const ZorphyValueDescriptor<TesseractRequest> descriptor =
      _TesseractRequestDescriptor._();

  static const String imagePointer = '/image';

  static const String languagePointer = '/language';

  static const String enginePointer = '/engine';

  static const String optionsPointer = '/options';

  static const String tessDataPathPointer = '/tessDataPath';

  TesseractRequestCopyWith get copyWith => _TesseractRequestCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TesseractRequest &&
        this.image == other.image &&
        this.language == other.language &&
        this.engine == other.engine &&
        ZorphyCollections.equals(this.options, other.options) &&
        this.tessDataPath == other.tessDataPath;
  }

  @override
  int get hashCode => Object.hashAll([
    image,
    language,
    engine,
    ZorphyCollections.hash(options),
    tessDataPath,
  ]);

  @override
  String toString() =>
      'TesseractRequest(image: ${image}, language: ${language}, engine: ${engine}, options: ${options}, tessDataPath: ${tessDataPath})';

  static ZorphyBoundaryResult<TesseractRequest> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<TesseractRequest>(
        targetType: 'TesseractRequest',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'image',
          'language',
          'engine',
          'options',
          'tessDataPath',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_image = rawMap['image'];
    final String? _image = _boundaryAs<String>(
      raw_image,
      imagePointer,
      violations,
    );
    final Object? raw_language = rawMap['language'];
    String? _language;
    if (rawMap.containsKey('language')) {
      _language = _boundaryAs<String>(
        raw_language,
        languagePointer,
        violations,
      );
    }
    final Object? raw_engine = rawMap['engine'];
    TesseractEngine? _engine;
    if (rawMap.containsKey('engine')) {
      _engine = ZorphyPatchWire.enumByName<TesseractEngine>(
        TesseractEngine.values,
        raw_engine,
        enginePointer,
        violations,
      );
    }
    final Object? raw_options = rawMap['options'];
    Map<String, String>? _options;
    if (rawMap.containsKey('options')) {
      final map_options = _boundaryObject(
        raw_options,
        optionsPointer,
        violations,
      );
      if (map_options != null) {
        final decoded_options = <String, String>{};
        for (final entry in map_options.entries) {
          final path_options =
              optionsPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          final element_options = _boundaryAs<String>(
            map_options[entry.key],
            path_options,
            violations,
          );
          if (element_options != null) {
            decoded_options[entry.key] = element_options;
          }
        }
        _options = decoded_options;
      }
    }
    final Object? raw_tessDataPath = rawMap['tessDataPath'];
    String? _tessDataPath;
    if (raw_tessDataPath != null) {
      _tessDataPath = _boundaryAs<String>(
        raw_tessDataPath,
        tessDataPathPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TesseractRequest>(
        targetType: 'TesseractRequest',
        violations: violations,
      );
    }
    return BoundaryOk<TesseractRequest>(
      TesseractRequest.fromTrusted(
        image: _image!,
        language: rawMap.containsKey('language')
            ? _language!
            : _zorphyDefault_language(),
        engine: rawMap.containsKey('engine')
            ? _engine!
            : _zorphyDefault_engine(),
        options: rawMap.containsKey('options')
            ? _options!
            : _zorphyDefault_options(),
        tessDataPath: _tessDataPath,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TesseractRequest',
      );
    }
    final map = <String, Object?>{};
    map['image'] = this.image;
    map['language'] = this.language;
    map['engine'] = EnumName(this.engine).name;
    map['options'] = this.options;
    final _tessDataPath = this.tessDataPath;
    if (_tessDataPath != null) {
      map['tessDataPath'] = _tessDataPath;
    }
    return map;
  }

  static String _zorphyDefault_language() {
    return 'eng';
  }

  static TesseractEngine _zorphyDefault_engine() {
    return TesseractEngine.defaultEngine;
  }

  static Map<String, String> _zorphyDefault_options() {
    return const <String, String>{};
  }

  static ZorphyBoundaryResult<TesseractRequest> fromJson(
    Map<String, dynamic> json,
  ) {
    return TesseractRequest.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TesseractRequest].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TesseractRequest, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      imagePointer => ZorphyLens<TesseractRequest, Object?>(
        path: imagePointer,
        get: (root) => root.image,
        set: (root, value) => root.copyWith(image: value as String),
      ),
      languagePointer => ZorphyLens<TesseractRequest, Object?>(
        path: languagePointer,
        get: (root) => root.language,
        set: (root, value) => root.copyWith(language: value as String),
      ),
      enginePointer => ZorphyLens<TesseractRequest, Object?>(
        path: enginePointer,
        get: (root) => root.engine,
        set: (root, value) => root.copyWith(engine: value as TesseractEngine),
      ),
      optionsPointer => ZorphyLens<TesseractRequest, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as Map<String, String>),
      ),
      tessDataPathPointer => ZorphyLens<TesseractRequest, Object?>(
        path: tessDataPathPointer,
        get: (root) => root.tessDataPath,
        set: (root, value) => root.copyWith(tessDataPath: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class TesseractRequestCopyWith {
  TesseractRequest call({
    String? image,
    String? language,
    TesseractEngine? engine,
    Map<String, String>? options,
    Object? tessDataPath = _sentinel,
  });
}

final class _TesseractRequestCopyWith implements TesseractRequestCopyWith {
  const _TesseractRequestCopyWith(this._value);

  final TesseractRequest _value;

  @override
  TesseractRequest call({
    Object? image,
    Object? language,
    Object? engine,
    Object? options,
    Object? tessDataPath = _sentinel,
  }) {
    _value;
    return TesseractRequest.fromTrusted(
      image: image == null ? _value.image : image as String,
      language: language == null ? _value.language : language as String,
      engine: engine == null ? _value.engine : engine as TesseractEngine,
      options: options == null
          ? _value.options
          : options as Map<String, String>,
      tessDataPath: _zorphyCopyWithIdentical(tessDataPath, _sentinel)
          ? _value.tessDataPath
          : tessDataPath as String?,
    );
  }
}

class TesseractRequestMockData {
  TesseractRequestMockData._();

  static TesseractRequest single({int seed = 0, int depth = 0}) {
    return TesseractRequest.fromTrusted(
      image: 'image-${seed}',
      language: 'language-${seed}',
      engine: TesseractEngine.values[seed % TesseractEngine.values.length],
      options: {'options-${seed}': 'options-${seed}'},
      tessDataPath: 'tessdatapath-${seed}',
    );
  }

  static TesseractRequest? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TesseractRequest> list({int count = 10}) {
    return List<TesseractRequest>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class TesseractRequestWireFixtures {
  TesseractRequestWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TesseractRequestMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('image'));
    maps.add(Map<String, Object?>.of(base)..['image'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['language'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['options'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['tessDataPath'] = 12345);
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [TesseractModel] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TesseractModel.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TesseractModelLenses {
  const TesseractModelLenses();

  ZorphyLens<TesseractModel, String> get id =>
      const ZorphyLens<TesseractModel, String>(
        path: TesseractModel.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(TesseractModel root) => root.id;

  static TesseractModel _setId(TesseractModel root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<TesseractModel, int> get byteLength =>
      const ZorphyLens<TesseractModel, int>(
        path: TesseractModel.byteLengthPointer,
        get: _getByteLength,
        set: _setByteLength,
      );

  static int _getByteLength(TesseractModel root) => root.byteLength;

  static TesseractModel _setByteLength(TesseractModel root, int value) =>
      root.copyWith(byteLength: value);
}

/// Typed lenses over [TesseractRequest] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TesseractRequest.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TesseractRequestLenses {
  const TesseractRequestLenses();

  ZorphyLens<TesseractRequest, String> get image =>
      const ZorphyLens<TesseractRequest, String>(
        path: TesseractRequest.imagePointer,
        get: _getImage,
        set: _setImage,
      );

  static String _getImage(TesseractRequest root) => root.image;

  static TesseractRequest _setImage(TesseractRequest root, String value) =>
      root.copyWith(image: value);

  ZorphyLens<TesseractRequest, String> get language =>
      const ZorphyLens<TesseractRequest, String>(
        path: TesseractRequest.languagePointer,
        get: _getLanguage,
        set: _setLanguage,
      );

  static String _getLanguage(TesseractRequest root) => root.language;

  static TesseractRequest _setLanguage(TesseractRequest root, String value) =>
      root.copyWith(language: value);

  ZorphyLens<TesseractRequest, TesseractEngine> get engine =>
      const ZorphyLens<TesseractRequest, TesseractEngine>(
        path: TesseractRequest.enginePointer,
        get: _getEngine,
        set: _setEngine,
      );

  static TesseractEngine _getEngine(TesseractRequest root) => root.engine;

  static TesseractRequest _setEngine(
    TesseractRequest root,
    TesseractEngine value,
  ) => root.copyWith(engine: value);

  ZorphyLens<TesseractRequest, Map<String, String>> get options =>
      const ZorphyLens<TesseractRequest, Map<String, String>>(
        path: TesseractRequest.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static Map<String, String> _getOptions(TesseractRequest root) => root.options;

  static TesseractRequest _setOptions(
    TesseractRequest root,
    Map<String, String> value,
  ) => root.copyWith(options: value);

  ZorphyLens<TesseractRequest, String?> get tessDataPath =>
      const ZorphyLens<TesseractRequest, String?>(
        path: TesseractRequest.tessDataPathPointer,
        get: _getTessDataPath,
        set: _setTessDataPath,
      );

  static String? _getTessDataPath(TesseractRequest root) => root.tessDataPath;

  static TesseractRequest _setTessDataPath(
    TesseractRequest root,
    String? value,
  ) => root.copyWith(tessDataPath: value);
}

/// Typed field descriptors over [TesseractModel] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TesseractModelFields.all`.
abstract final class TesseractModelFields {
  static const ZorphyField<TesseractModel, String> id =
      ZorphyField<TesseractModel, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: TesseractModel.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<TesseractModel, int> byteLength =
      ZorphyField<TesseractModel, int>(
        name: 'byteLength',
        jsonKey: 'byteLength',
        pointer: TesseractModel.byteLengthPointer,
        get: _getByteLength,
        set: _setByteLength,
      );

  static final List<ZorphyField<TesseractModel, Object?>> all =
      List.unmodifiable([id.asObject, byteLength.asObject]);

  static String _getId(TesseractModel root) => root.id;

  static TesseractModel _setId(TesseractModel root, String value) =>
      root.copyWith(id: value);

  static int _getByteLength(TesseractModel root) => root.byteLength;

  static TesseractModel _setByteLength(TesseractModel root, int value) =>
      root.copyWith(byteLength: value);
}

/// Typed field descriptors over [TesseractRequest] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TesseractRequestFields.all`.
abstract final class TesseractRequestFields {
  static const ZorphyField<TesseractRequest, String> image =
      ZorphyField<TesseractRequest, String>(
        name: 'image',
        jsonKey: 'image',
        pointer: TesseractRequest.imagePointer,
        get: _getImage,
        set: _setImage,
      );

  static const ZorphyField<TesseractRequest, String> language =
      ZorphyField<TesseractRequest, String>(
        name: 'language',
        jsonKey: 'language',
        pointer: TesseractRequest.languagePointer,
        get: _getLanguage,
        set: _setLanguage,
      );

  static const ZorphyField<TesseractRequest, TesseractEngine> engine =
      ZorphyField<TesseractRequest, TesseractEngine>(
        name: 'engine',
        jsonKey: 'engine',
        pointer: TesseractRequest.enginePointer,
        get: _getEngine,
        set: _setEngine,
      );

  static const ZorphyField<TesseractRequest, Map<String, String>> options =
      ZorphyField<TesseractRequest, Map<String, String>>(
        name: 'options',
        jsonKey: 'options',
        pointer: TesseractRequest.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static const ZorphyField<TesseractRequest, String?> tessDataPath =
      ZorphyField<TesseractRequest, String?>(
        name: 'tessDataPath',
        jsonKey: 'tessDataPath',
        pointer: TesseractRequest.tessDataPathPointer,
        get: _getTessDataPath,
        set: _setTessDataPath,
      );

  static final List<ZorphyField<TesseractRequest, Object?>> all =
      List.unmodifiable([
        image.asObject,
        language.asObject,
        engine.asObject,
        options.asObject,
        tessDataPath.asObject,
      ]);

  static String _getImage(TesseractRequest root) => root.image;

  static TesseractRequest _setImage(TesseractRequest root, String value) =>
      root.copyWith(image: value);

  static String _getLanguage(TesseractRequest root) => root.language;

  static TesseractRequest _setLanguage(TesseractRequest root, String value) =>
      root.copyWith(language: value);

  static TesseractEngine _getEngine(TesseractRequest root) => root.engine;

  static TesseractRequest _setEngine(
    TesseractRequest root,
    TesseractEngine value,
  ) => root.copyWith(engine: value);

  static Map<String, String> _getOptions(TesseractRequest root) => root.options;

  static TesseractRequest _setOptions(
    TesseractRequest root,
    Map<String, String> value,
  ) => root.copyWith(options: value);

  static String? _getTessDataPath(TesseractRequest root) => root.tessDataPath;

  static TesseractRequest _setTessDataPath(
    TesseractRequest root,
    String? value,
  ) => root.copyWith(tessDataPath: value);
}

/// The reflection-free value descriptor for [TesseractModel] (arrrrny/zorphy#1167).
final class _TesseractModelDescriptor
    implements ZorphyValueDescriptor<TesseractModel> {
  const _TesseractModelDescriptor._();

  static final List<ZorphyDescriptorField<TesseractModel, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TesseractModel, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<TesseractModel, Object?>(
      'byteLength',
      (entity) => entity.byteLength,
      (entity, value) => entity.copyWith(byteLength: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TesseractModel.idPointer,
    TesseractModel.byteLengthPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TesseractModel.idPointer,
    TesseractModel.byteLengthPointer,
  ];

  String get typeName {
    return 'TesseractModel';
  }

  List<ZorphyDescriptorField<TesseractModel, Object?>> get fields {
    return [
      ZorphyDescriptorField<TesseractModel, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<TesseractModel, Object?>(
        'byteLength',
        (entity) => entity.byteLength,
        (entity, value) => entity.copyWith(byteLength: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(TesseractModel entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TesseractModel> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TesseractModel.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TesseractModel, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TesseractModel, Object?>? _descriptorByPointer(
    String pointer,
  ) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}

/// The reflection-free value descriptor for [TesseractRequest] (arrrrny/zorphy#1167).
final class _TesseractRequestDescriptor
    implements ZorphyValueDescriptor<TesseractRequest> {
  const _TesseractRequestDescriptor._();

  static final List<ZorphyDescriptorField<TesseractRequest, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TesseractRequest, Object?>(
      'image',
      (entity) => entity.image,
      (entity, value) => entity.copyWith(image: value as String),
    )),
    (ZorphyDescriptorField<TesseractRequest, Object?>(
      'language',
      (entity) => entity.language,
      (entity, value) => entity.copyWith(language: value as String),
    )),
    (ZorphyDescriptorField<TesseractRequest, Object?>(
      'engine',
      (entity) => entity.engine,
      (entity, value) => entity.copyWith(engine: value as TesseractEngine),
    )),
    (ZorphyDescriptorField<TesseractRequest, Object?>(
      'options',
      (entity) => entity.options,
      (entity, value) => entity.copyWith(options: value as Map<String, String>),
    )),
    (ZorphyDescriptorField<TesseractRequest, Object?>(
      'tessDataPath',
      (entity) => entity.tessDataPath,
      (entity, value) => entity.copyWith(tessDataPath: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TesseractRequest.imagePointer,
    TesseractRequest.languagePointer,
    TesseractRequest.enginePointer,
    TesseractRequest.optionsPointer,
    TesseractRequest.tessDataPathPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TesseractRequest.imagePointer,
    TesseractRequest.languagePointer,
    TesseractRequest.enginePointer,
    TesseractRequest.optionsPointer,
    TesseractRequest.tessDataPathPointer,
  ];

  String get typeName {
    return 'TesseractRequest';
  }

  List<ZorphyDescriptorField<TesseractRequest, Object?>> get fields {
    return [
      ZorphyDescriptorField<TesseractRequest, Object?>(
        'image',
        (entity) => entity.image,
        (entity, value) => entity.copyWith(image: value as String),
      ),
      ZorphyDescriptorField<TesseractRequest, Object?>(
        'language',
        (entity) => entity.language,
        (entity, value) => entity.copyWith(language: value as String),
      ),
      ZorphyDescriptorField<TesseractRequest, Object?>(
        'engine',
        (entity) => entity.engine,
        (entity, value) => entity.copyWith(engine: value as TesseractEngine),
      ),
      ZorphyDescriptorField<TesseractRequest, Object?>(
        'options',
        (entity) => entity.options,
        (entity, value) =>
            entity.copyWith(options: value as Map<String, String>),
      ),
      ZorphyDescriptorField<TesseractRequest, Object?>(
        'tessDataPath',
        (entity) => entity.tessDataPath,
        (entity, value) => entity.copyWith(tessDataPath: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(TesseractRequest entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TesseractRequest> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TesseractRequest.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TesseractRequest, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TesseractRequest, Object?>? _descriptorByPointer(
    String pointer,
  ) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}
