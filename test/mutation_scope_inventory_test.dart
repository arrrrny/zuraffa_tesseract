import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// Every hand-written source is swept or declared, never neither and never both.
///
/// `mutation-scope.xml` and `mutation-sweep-backlog.txt` are the two lists the
/// mutation gate sweeps from. This test holds them against the filesystem so a
/// new hand-written source that lands in NEITHER fails the build instead of
/// silently growing an ungraded part. Generated outputs (`*.zorphy.dart`,
/// `*.g.dart`, `*.zfa.dart`, `*.g.theme.dart`) are excluded by the gate by
/// default and covered by emitted contract suites, so they are not hand-written
/// sources and must not appear in either list.
///
/// The backlog ceiling is 0 (the ratchet): every source is swept clean at 100%,
/// so a backlog row is a regression the ratchet must undo. A row is
/// `<path>\t<reason>` where the reason carries a measurement.
const int mutationBacklogBudget = 0;

/// Generated suffixes the gate excludes by default (`includeGenerated` is off).
const List<String> generatedSuffixes = <String>[
  '.zorphy.dart',
  '.g.dart',
  '.zfa.dart',
  '.g.theme.dart',
];

/// The root workspace package; its `root` in the package config is the repo root.
const String _rootPackageName = 'zuraffa_tesseract_workspace';

void main() {
  group('the mutation scope is exhaustive', () {
    late String root;

    setUpAll(() => root = _repoRoot());

    test('every hand-written source is in exactly one of scope or backlog', () {
      final sources = _handWrittenSources(root);
      expect(
        sources,
        isNotEmpty,
        reason: 'no hand-written sources under packages/*/lib',
      );

      final scopeFile = File('$root/mutation-scope.xml');
      expect(
        scopeFile.existsSync(),
        isTrue,
        reason: 'mutation-scope.xml is missing at the repo root',
      );
      final scoped = _entries(scopeFile.readAsStringSync());
      final backlog = _backlogRows(
        _readIfExists('$root/mutation-sweep-backlog.txt'),
      );

      final both = scoped.where(backlog.contains).toList()..sort();
      expect(
        both,
        isEmpty,
        reason: 'a swept file is never also backlog:\n${both.join('\n')}',
      );

      final uncovered =
          sources
              .where((p) => !scoped.contains(p) && !backlog.contains(p))
              .toList()
            ..sort();
      expect(
        uncovered,
        isEmpty,
        reason:
            'these hand-written sources are neither swept nor declared — add a clean '
            'sweep to mutation-scope.xml or a measured row to mutation-sweep-backlog.txt:\n'
            '${uncovered.join('\n')}',
      );
    });

    test(
      'the scope lists only real hand-written files — never generated or stale',
      () {
        final sources = _handWrittenSources(root).toSet();
        final scoped = _entries(
          File('$root/mutation-scope.xml').readAsStringSync(),
        );
        final notSource = scoped.where((p) => !sources.contains(p)).toList()
          ..sort();
        expect(
          notSource,
          isEmpty,
          reason:
              'mutation-scope.xml lists files that are not hand-written sources '
              '(generated, stale, or outside packages/*/lib):\n${notSource.join('\n')}',
        );
      },
    );

    test('the backlog never grows past the ratchet ceiling', () {
      final rows = _backlogRows(
        _readIfExists('$root/mutation-sweep-backlog.txt'),
      );
      expect(
        rows.length,
        lessThanOrEqualTo(mutationBacklogBudget),
        reason:
            'backlog has ${rows.length} rows; the ceiling is $mutationBacklogBudget',
      );
    });

    test('every backlog row names a real file and carries a reason', () {
      final backlogPath = File('$root/mutation-sweep-backlog.txt');
      if (!backlogPath.existsSync()) return;
      for (final line in backlogPath.readAsLinesSync()) {
        final t = line.trim();
        if (t.isEmpty || t.startsWith('#')) continue;
        expect(
          t.contains('\t'),
          isTrue,
          reason: 'a backlog row is "<path>\\t<reason>": "$t"',
        );
        final path = t.split('\t').first.trim();
        expect(
          File('$root/$path').existsSync(),
          isTrue,
          reason: 'backlog names a file that does not exist: $path',
        );
      }
    });
  });
}

/// The authority the manifest must account for 100%: every hand-written `.dart`
/// under `packages/*/lib` — `lib/src` recursively plus the `lib/*.dart` barrels
/// the per-package scopes include — repo-relative and sorted, generated
/// outputs excluded.
List<String> _handWrittenSources(String root) {
  final packages =
      Directory('$root/packages')
          .listSync()
          .whereType<Directory>()
          .where((d) => File('${d.path}/pubspec.yaml').existsSync())
          .map((d) => d.path)
          .toList()
        ..sort();

  final files = <String>[];
  for (final pkg in packages) {
    final lib = Directory('$pkg/lib');
    if (!lib.existsSync()) continue;
    for (final f in _dartUnder(lib)) {
      final rel = _rel(root, f);
      if (_isGenerated(rel)) continue;
      files.add(rel);
    }
  }
  files.sort();
  return files;
}

/// `.dart` files under [lib]: `lib/src` recursively and `lib/*.dart` at the top
/// level (the barrels). Nothing else under `lib/` is in scope.
List<File> _dartUnder(Directory lib) {
  final out = <File>[];
  final src = Directory('${lib.path}/src');
  if (src.existsSync()) {
    for (final e in src.listSync(recursive: true)) {
      if (e is File && e.path.endsWith('.dart')) out.add(e);
    }
  }
  for (final e in lib.listSync()) {
    if (e is File && e.path.endsWith('.dart')) out.add(e);
  }
  return out;
}

bool _isGenerated(String repoRelativePath) {
  final normalized = repoRelativePath.replaceAll(r'\', '/');
  return generatedSuffixes.any(normalized.endsWith);
}

String _rel(String root, File f) =>
    f.path.replaceAll(r'\', '/').replaceFirst('$root/', '');

List<String> _entries(String xml) =>
    RegExp(
        r'<file>([^<]*)</file>',
      ).allMatches(_stripComments(xml)).map((m) => m.group(1)!.trim()).toList()
      ..sort();

String _stripComments(String xml) =>
    xml.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

List<String> _backlogRows(String? content) {
  if (content == null) return const <String>[];
  return content
      .split('\n')
      .where((l) => l.trim().isNotEmpty && !l.trim().startsWith('#'))
      .map((l) => l.split('\t').first.trim())
      .toList()
    ..sort();
}

String? _readIfExists(String path) =>
    File(path).existsSync() ? File(path).readAsStringSync() : null;

/// The repo root: read it from the root package's entry in
/// `.dart_tool/package_config.json` (walking up from the cwd to find that file),
/// so the result is the real workspace root and does not depend on counting path
/// segments or on the cwd being the root. Deliberately does NOT use
/// `Isolate.resolvePackageUri` — the Flutter test runner throws
/// "Unsupported operation" for it — and is plain file I/O, so it runs under both
/// `dart test` and `flutter test`.
String _repoRoot() {
  var dir = Directory.current;
  while (true) {
    final config = File('${dir.path}/.dart_tool/package_config.json');
    if (config.existsSync()) {
      final root = _rootPackageRoot(config.readAsStringSync());
      if (root != null) return root;
    }
    final pubspec = File('${dir.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        pubspec.readAsStringSync().contains('workspace:')) {
      return dir.path; // fallback: this directory is the workspace root
    }
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }
  throw StateError(
    'could not locate the workspace root from ${Directory.current.path}',
  );
}

/// The `root` directory of [_rootPackageName] in a package_config document, or
/// null when it is absent/unreadable.
String? _rootPackageRoot(String packageConfigJson) {
  try {
    final map = jsonDecode(packageConfigJson) as Map<String, dynamic>;
    for (final entry
        in (map['packages'] as List).cast<Map<String, dynamic>>()) {
      if (entry['name'] == _rootPackageName) {
        final root = entry['root'] as String;
        return root.endsWith('/') ? root.substring(0, root.length - 1) : root;
      }
    }
  } catch (_) {
    // fall through to the caller's fallback
  }
  return null;
}
