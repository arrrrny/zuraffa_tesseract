// The kernel's shared platform conformance suite, run against the app-facing
// package (zuraffa_core#362): registerWith binds a port, a cancelled context
// stays a typed failure, the taxonomy classifies platform errors, and
// TesseractModule.stop() leaks nothing.
import 'dart:async';

import 'package:test/test.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

/// The implementation-specific adapter the suite drives.
class _TesseractConformanceSubject implements ZfaPlatformConformanceSubject {
  _TesseractConformanceSubject() : _port = _ConformancePort();

  final _ConformancePort _port;

  late final ZfaModule _module = TesseractModule(port: _port);

  @override
  String get name => 'zuraffa_tesseract';

  @override
  ZfaModule get module => _module;

  @override
  ZfaContext liveContext() => ZfaContext.root();

  @override
  ZfaContext cancelledContext() {
    final cancellation = CancellationToken();
    final context = ZfaContext.root(cancellation: cancellation);
    cancellation.cancel();
    return context;
  }

  @override
  Future<Result<Object?, AppFailure>> invoke(ZfaContext context) {
    // The real guarded boundary: the shared envelope the adapters call.
    return TesseractPlatformEnvelope(
      invoke: (_, _) async => <String, Object?>{'text': 'ok'},
    ).call('extractText', const <String, Object?>{}, context: context);
  }

  @override
  Map<Object, String> get platformErrors => <Object, String>{
    StateError('a native error'): zfaPlatformNativeErrorCode,
    AppFailure.network(message: 'offline', code: 'offline'): 'offline',
  };

  @override
  ZfaPlatformPort? registerWith() => _port;

  @override
  int get liveResourceCount => _port.modelStore.length;
}

/// A concrete port: the lifecycle mixin's minimum plus the channel members.
class _ConformancePort extends TesseractPort with TesseractModelLifecycle {
  @override
  final TesseractModelStore modelStore = TesseractModelStore();

  @override
  final ZfaComputePool computePool = const InlineComputePool();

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
  }) async => const Ok<TesseractText, AppFailure>(TesseractText(''));
}

void main() {
  const harness = ZfaConformanceHarness(
    group: group,
    test: test,
    expectEqual: expect,
    fail: fail,
    addTearDown: addTearDown,
  );

  ZfaPlatformConformanceSuite(
    harness: harness,
    subject: _TesseractConformanceSubject(),
  ).run();
}
