// Fail-closed coverage-gate tests (issue #8).
//
// The gate (scripts/coverage_gate.sh) grades packages/zuraffa_tesseract/lib/
// against coverage-floor.txt and must exit non-zero when the coverage drops
// below the floor, when the measured total is 0 (vacuous), or when the lcov
// is missing. The fixtures are minimal lcov files; the gate runs in
// --lcov-input mode so no suite run is needed.
import 'dart:io';

import 'package:test/test.dart';

/// The workspace root: the nearest ancestor whose pubspec declares
/// `workspace:` (same convention as federated_blueprint_test.dart).
/// `dart test` may run from the root or from a member.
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

typedef _Case = ({String name, String lcov, String floor, bool expectPass});

List<_Case> _cases() {
  final f = '${_workspaceRoot().path}/test/fixtures/coverage_gate';
  return [
    (
      name: 'above floor passes',
      lcov: '$f/ok.lcov',
      floor: '$f/floor_low.txt',
      expectPass: true,
    ),
    (
      name: 'below floor fails',
      lcov: '$f/ok.lcov',
      floor: '$f/floor_high.txt',
      expectPass: false,
    ),
    (
      // The gate must fail on a measured tree with 0 executable lines.
      // zci alone reports this as a vacuous pass (exit 0); the guard in
      // scripts/coverage_gate.sh is what turns it into a failure.
      name: 'total == 0 (vacuous) fails',
      lcov: '$f/vacuous.lcov',
      floor: '$f/floor_low.txt',
      expectPass: false,
    ),
    (
      name: 'missing lcov fails',
      lcov: '$f/does_not_exist.lcov',
      floor: '$f/floor_low.txt',
      expectPass: false,
    ),
  ];
}

void main() {
  for (final c in _cases()) {
    test(c.name, () async {
      final result = await Process.run('bash', [
        '${_workspaceRoot().path}/scripts/coverage_gate.sh',
        '--floor',
        c.floor,
        '--lcov-input',
        c.lcov,
      ]);
      expect(
        result.exitCode == 0,
        c.expectPass,
        reason:
            'expected pass=${c.expectPass}, exit=${result.exitCode}\n'
            'stdout:\n${result.stdout}\nstderr:\n${result.stderr}',
      );
    });
  }
}
