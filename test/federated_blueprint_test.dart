// Pins the federated blueprint (zuraffa_codegen#751, zuraffa_core#362) so a
// later edit cannot silently regress it: the release gate runs this test on
// every change, without needing zfa or zci installed.
import 'dart:io';

import 'package:test/test.dart';

/// The workspace root: the nearest ancestor whose pubspec declares
/// `workspace:`. `dart test` may run from the root or from a member.
Directory _workspaceRoot() {
  var directory = Directory.current;
  while (true) {
    final pubspec = File('${directory.path}/pubspec.yaml');
    if (pubspec.existsSync() &&
        pubspec.readAsStringSync().contains('\nworkspace:')) {
      return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('no workspace root above ${Directory.current.path}');
    }
    directory = parent;
  }
}

String _read(Directory root, String relative) =>
    File('${root.path}/$relative').readAsStringSync();

/// The members declared by the root pubspec's `workspace:` list.
List<String> _members(Directory root) {
  final lines = _read(root, 'pubspec.yaml').split('\n');
  final members = <String>[];
  var inWorkspace = false;
  for (final line in lines) {
    if (line.trimRight() == 'workspace:') {
      inWorkspace = true;
      continue;
    }
    if (!inWorkspace) continue;
    final match = RegExp(r'^\s*-\s*(\S+)\s*$').firstMatch(line);
    if (match != null) {
      members.add(match.group(1)!);
      continue;
    }
    if (line.isNotEmpty && !line.startsWith(' ')) inWorkspace = false;
  }
  return members;
}

/// The entries of one top-level dependency section (`dependencies:`, …).
List<String> _dependencyNames(String pubspec, String section) {
  final lines = pubspec.split('\n');
  final names = <String>[];
  var inside = false;
  for (final line in lines) {
    if (RegExp('^$section:\\s*\$').hasMatch(line)) {
      inside = true;
      continue;
    }
    if (!inside) continue;
    if (line.isNotEmpty && !line.startsWith(' ')) break;
    final match = RegExp(r'^  ([A-Za-z0-9_]+):').firstMatch(line);
    if (match != null) names.add(match.group(1)!);
  }
  return names;
}

String _version(String pubspec) =>
    RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec)?.group(1) ??
    '<none>';

void main() {
  final root = _workspaceRoot();
  final members = _members(root);
  final app = _read(root, 'packages/zuraffa_tesseract/pubspec.yaml');
  final interface = _read(
    root,
    'packages/zuraffa_tesseract_platform_interface/pubspec.yaml',
  );

  group('federated blueprint', () {
    test('the workspace declares every member', () {
      expect(
        members,
        containsAll(<String>[
          'packages/zuraffa_tesseract',
          'packages/zuraffa_tesseract_platform_interface',
          'packages/zuraffa_tesseract_android',
          'packages/zuraffa_tesseract_darwin',
          'packages/zuraffa_tesseract_linux',
          'packages/zuraffa_tesseract_web',
        ]),
      );
    });

    test(
      'the app-facing package is pure Dart with no Flutter plugin endorsements',
      () {
        // Issue #16: the four adapters are opt-in non-plugin Dart wrappers (they
        // bridge to the external tesseract_ocr plugin), so zuraffa_tesseract must
        // not claim Flutter plugin platforms with default_package endorsements to
        // non-plugin packages. This assertion is red until the endorsements are
        // removed from packages/zuraffa_tesseract/pubspec.yaml.
        expect(app, isNot(contains('default_package')));
        expect(
          RegExp(r'^\s*flutter:\s*\n\s*plugin:', multiLine: true).hasMatch(app),
          isFalse,
          reason: 'zuraffa_tesseract must not declare a flutter.plugin section',
        );
      },
    );

    test(
      'every platform adapter is a non-plugin wrapper, not a Flutter plugin',
      () {
        for (final member in [
          'packages/zuraffa_tesseract_android',
          'packages/zuraffa_tesseract_darwin',
          'packages/zuraffa_tesseract_linux',
          'packages/zuraffa_tesseract_web',
        ]) {
          final pubspec = _read(root, '$member/pubspec.yaml');
          expect(
            RegExp(
              r'^\s*flutter:\s*\n\s*plugin:',
              multiLine: true,
            ).hasMatch(pubspec),
            isFalse,
            reason: '$member must not declare a flutter.plugin section',
          );
          expect(pubspec, isNot(contains('default_package')));
        }
      },
    );

    test('every member is in lockstep', () {
      final versions = <String, String>{
        for (final member in members)
          member: _version(_read(root, '$member/pubspec.yaml')),
      };
      expect(versions.values.toSet(), hasLength(1), reason: '$versions');
      expect(versions.values.toSet().single, isNot('<none>'));
    });

    test('the platform interface depends on zuraffa_core only', () {
      expect(_dependencyNames(interface, 'dependencies'), <String>[
        'zuraffa_core',
      ]);
      expect(_dependencyNames(interface, 'dependency_overrides'), isEmpty);
    });

    test('the platform interface declares the port contract', () {
      final sources =
          Directory(
                '${root.path}/packages/zuraffa_tesseract_platform_interface/lib',
              )
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart'))
              .map((file) => file.readAsStringSync())
              .join('\n');
      expect(sources, contains('verifyToken'));
      expect(sources, contains('ZfaPlatformPort'));
      expect(sources, isNot(contains('package:flutter/')));
      expect(sources, isNot(contains('package:zuraffa_tesseract/')));
    });

    test('the ZfaModule disposes the platform in stop()', () {
      final module = _read(
        root,
        'packages/zuraffa_tesseract/lib/src/tesseract_module.dart',
      );
      expect(module, contains('extends ZfaModule'));
      expect(RegExp(r'Future<void>\s+stop\s*\(').hasMatch(module), isTrue);
      expect(module, contains('dispose('));
    });

    test('the launch CI is a SHA-pinned zuraffa_ci caller', () {
      final ci = _read(root, '.github/workflows/ci.yml');
      expect(ci, contains('permissions:'));
      expect(ci, contains('contents: read'));
      expect(
        ci,
        contains(
          'arrrrny/zuraffa_ci/.github/workflows/reusable-federated-plugin.yml@',
        ),
      );
      final uses = RegExp(
        r'uses:\s*([^\s#]+)',
      ).allMatches(ci).map((match) => match.group(1)!);
      for (final action in uses) {
        expect(
          RegExp(r'@[0-9a-f]{40}$').hasMatch(action),
          isTrue,
          reason: '$action is not SHA-pinned',
        );
      }
    });

    test('the mutation gate is a SHA-pinned diff caller', () {
      final mutation = _read(root, '.github/workflows/mutation.yml');
      expect(
        mutation,
        contains(
          'arrrrny/zuraffa_mutation_gate/.github/workflows/'
          'reusable-mutation.yml@',
        ),
      );
      expect(
        RegExp(
          r'arrrrny/zuraffa_mutation_gate/\.github/workflows/'
          r'reusable-mutation\.yml@[0-9a-f]{40}$',
          multiLine: true,
        ).hasMatch(mutation),
        isTrue,
      );
      expect(mutation, contains('mode: sharded'));
    });

    test('the local gate exists', () {
      expect(File('${root.path}/scripts/local_ci.sh').existsSync(), isTrue);
    });
  });
}
