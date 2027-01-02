// dart format width=80
part of 'tesseract_value.dart';

// ignore_for_file: type=lint
final class TesseractText
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const TesseractText(this.text);

  const TesseractText.fromTrusted({required this.text});

  final String text;

  static const TesseractTextLenses lenses = TesseractTextLenses();

  static const ZorphyValueDescriptor<TesseractText> descriptor =
      _TesseractTextDescriptor._();

  static const String textPointer = '/text';

  TesseractTextCopyWith get copyWith => _TesseractTextCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TesseractText && this.text == other.text;
  }

  @override
  int get hashCode => Object.hashAll([text]);

  @override
  String toString() => 'TesseractText(text: ${text})';

  static ZorphyBoundaryResult<TesseractText> fromWire(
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
      return BoundaryErr<TesseractText>(
        targetType: 'TesseractText',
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
        if (!<String>{'text'}.contains(key)) {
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
    final Object? raw_text = rawMap['text'];
    final String? _text = _boundaryAs<String>(
      raw_text,
      textPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<TesseractText>(
        targetType: 'TesseractText',
        violations: violations,
      );
    }
    return BoundaryOk<TesseractText>(TesseractText.fromTrusted(text: _text!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TesseractText',
      );
    }
    final map = <String, Object?>{};
    map['text'] = this.text;
    return map;
  }

  static ZorphyBoundaryResult<TesseractText> fromJson(
    Map<String, dynamic> json,
  ) {
    return TesseractText.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TesseractText].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TesseractText, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      textPointer => ZorphyLens<TesseractText, Object?>(
        path: textPointer,
        get: (root) => root.text,
        set: (root, value) => root.copyWith(text: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class TesseractTextCopyWith {
  TesseractText call({String? text});
}

final class _TesseractTextCopyWith implements TesseractTextCopyWith {
  const _TesseractTextCopyWith(this._value);

  final TesseractText _value;

  @override
  TesseractText call({Object? text}) {
    _value;
    return TesseractText.fromTrusted(
      text: text == null ? _value.text : text as String,
    );
  }
}

class TesseractTextMockData {
  TesseractTextMockData._();

  static TesseractText single({int seed = 0, int depth = 0}) {
    return TesseractText.fromTrusted(text: 'text-${seed}');
  }

  static TesseractText? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TesseractText> list({int count = 10}) {
    return List<TesseractText>.generate(count, (index) => single(seed: index));
  }
}

class TesseractTextWireFixtures {
  TesseractTextWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TesseractTextMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('text'));
    maps.add(Map<String, Object?>.of(base)..['text'] = 12345);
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

/// Typed lenses over [TesseractText] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TesseractText.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TesseractTextLenses {
  const TesseractTextLenses();

  ZorphyLens<TesseractText, String> get text =>
      const ZorphyLens<TesseractText, String>(
        path: TesseractText.textPointer,
        get: _getText,
        set: _setText,
      );

  static String _getText(TesseractText root) => root.text;

  static TesseractText _setText(TesseractText root, String value) =>
      root.copyWith(text: value);
}

/// Typed field descriptors over [TesseractText] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TesseractTextFields.all`.
abstract final class TesseractTextFields {
  static const ZorphyField<TesseractText, String> text =
      ZorphyField<TesseractText, String>(
        name: 'text',
        jsonKey: 'text',
        pointer: TesseractText.textPointer,
        get: _getText,
        set: _setText,
      );

  static final List<ZorphyField<TesseractText, Object?>> all =
      List.unmodifiable([text.asObject]);

  static String _getText(TesseractText root) => root.text;

  static TesseractText _setText(TesseractText root, String value) =>
      root.copyWith(text: value);
}

/// The reflection-free value descriptor for [TesseractText] (arrrrny/zorphy#1167).
final class _TesseractTextDescriptor
    implements ZorphyValueDescriptor<TesseractText> {
  const _TesseractTextDescriptor._();

  static final List<ZorphyDescriptorField<TesseractText, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TesseractText, Object?>(
      'text',
      (entity) => entity.text,
      (entity, value) => entity.copyWith(text: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [TesseractText.textPointer];

  static final List<String> _descriptorWirePointers = [
    TesseractText.textPointer,
  ];

  String get typeName {
    return 'TesseractText';
  }

  List<ZorphyDescriptorField<TesseractText, Object?>> get fields {
    return [
      ZorphyDescriptorField<TesseractText, Object?>(
        'text',
        (entity) => entity.text,
        (entity, value) => entity.copyWith(text: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(TesseractText entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TesseractText> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TesseractText.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<TesseractText, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<TesseractText, Object?>? _descriptorByPointer(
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
