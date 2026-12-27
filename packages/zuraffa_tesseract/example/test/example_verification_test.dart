import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_android/zuraffa_tesseract_android.dart';
import 'package:zuraffa_tesseract_darwin/zuraffa_tesseract_darwin.dart';
import 'package:zuraffa_tesseract_linux/zuraffa_tesseract_linux.dart';
import 'package:zuraffa_tesseract_web/zuraffa_tesseract_web.dart';

class _OfflineLifecyclePort extends TesseractPort with TesseractModelLifecycle {
  _OfflineLifecyclePort({
    ZfaComputePool? computePool,
    TesseractModelStore? models,
    this.failUnload = false,
  }) : computePool = computePool ?? const InlineComputePool(),
       modelStore = models ?? TesseractModelStore();

  @override
  final ZfaComputePool computePool;

  @override
  final TesseractModelStore modelStore;

  final bool failUnload;
  int recognizeCalls = 0;
  int disposeCalls = 0;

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
  }) async {
    recognizeCalls++;
    final abort = context.abortFailure;
    if (abort != null) return Result.err(abort);
    return Ok<TesseractText, AppFailure>(
      TesseractText('[$modelId:${request.language}] ${request.image}'),
    );
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async {
    if (failUnload) {
      return Result.err(
        AppFailure.unexpected(
          message: 'refused to unload',
          code: 'unload_failed',
        ),
      );
    }
    return super.unloadModel(id: id, context: context);
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
    await super.dispose();
  }
}

class _CancellingPool implements ZfaComputePool {
  _CancellingPool(this.cancellation);

  final CancellationToken cancellation;

  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async {
    cancellation.cancel();
    return Ok<O, AppFailure>(work(input));
  }
}

void _logPass(String id, String title) {
  stdout.writeln('[PASS] $id: $title');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(androidTesseractMethodChannel, null);
    messenger.setMockMethodCallHandler(darwinTesseractMethodChannel, null);
    messenger.setMockMethodCallHandler(linuxTesseractMethodChannel, null);
  });

  test('REQ-01: Zorphy v3 domain archetypes, ops & companions', () {
    // TesseractEngine coverage
    expect(TesseractEngine.values, hasLength(3));
    expect(TesseractEngine.vision.wireValue, 'vision');
    expect(TesseractEngine.tesseract.toString(), 'tesseract');
    expect(TesseractEngine.tryParse('DEFAULT'), TesseractEngine.defaultEngine);
    expect(TesseractEngine.tryParse('Vision'), TesseractEngine.vision);
    expect(
      TesseractEngine.tryParse(TesseractEngine.tesseract),
      TesseractEngine.tesseract,
    );
    expect(TesseractEngine.tryParse('bogus'), isNull);
    expect(TesseractEngine.tryParse(123), isNull);

    // TesseractModel + companions
    const model = TesseractModel(id: 'eng', byteLength: 4096);
    expect(model.id, 'eng');
    expect(model.byteLength, 4096);
    expect(TesseractModel.idPointer, '/id');
    expect(TesseractModel.byteLengthPointer, '/byteLength');
    expect(TesseractModel.descriptor.typeName, 'TesseractModel');
    expect(TesseractModelFields.all, hasLength(2));
    expect(TesseractModel.lenses.id.get(model), 'eng');
    expect(TesseractModel.resolvePath('/byteLength')?.get(model), 4096);
    expect(TesseractModel.resolvePath('/missing'), isNull);

    final modelWire = model.toWire();
    final modelFromWire = TesseractModel.fromWire(
      modelWire,
      mode: ZorphyWireMode.strict,
    );
    expect(modelFromWire.isOk, isTrue);
    expect(modelFromWire.valueOrNull, model);
    expect(TesseractModel.fromJson(model.toJson()).valueOrNull, model);

    final modelCopy = model.copyWith(byteLength: 8192);
    expect(modelCopy.byteLength, 8192);
    expect(modelCopy == model, isFalse);
    expect(model.toString(), contains('eng'));
    expect(TesseractModelMockData.single(seed: 1), isA<TesseractModel>());
    expect(TesseractModelMockData.maybeSingle(seed: 2), isNotNull);
    expect(TesseractModelMockData.list(count: 3), hasLength(3));

    // TesseractRequest + ops + companions
    final mutableOptions = <String, String>{'preserve_interword_spaces': '1'};
    final request = TesseractRequest.fromTrusted(
      image: 'https://example.com/page.png',
      language: 'eng+tur',
      engine: TesseractEngine.tesseract,
      options: mutableOptions,
      tessDataPath: '/opt/tessdata',
    );
    // Battle-test probe: mutating caller map after fromTrusted must not leak.
    mutableOptions['preserve_interword_spaces'] = '0';
    mutableOptions['tessedit_pageseg_mode'] = '6';
    final encoded = request.encode();
    expect(encoded['imagePath'], 'https://example.com/page.png');
    expect(encoded['language'], 'eng+tur');
    expect(encoded['engine'], 'tesseract');
    expect(encoded['tessData'], '/opt/tessdata');
    expect(encoded['options'], const <String, String>{
      'preserve_interword_spaces': '1',
    });

    expect(request.usesVision, isFalse);
    expect(
      const TesseractRequest(
        image: 'a.png',
        engine: TesseractEngine.vision,
      ).usesVision,
      isTrue,
    );
    expect(
      const TesseractRequest(
        image: 'a.png',
        engine: TesseractEngine.defaultEngine,
      ).usesVision,
      isFalse,
    );

    final reqRoundTrip = TesseractRequest.fromWire(
      request.toWire(),
      mode: ZorphyWireMode.strict,
    );
    expect(reqRoundTrip.isOk, isTrue);
    expect(reqRoundTrip.valueOrNull, request);
    expect(TesseractRequest.fromJson(request.toJson()).valueOrNull, request);
    expect(TesseractRequestFields.all, hasLength(5));
    expect(TesseractRequest.lenses.language.get(request), 'eng+tur');
    expect(
      TesseractRequest.resolvePath('/engine')?.get(request),
      request.engine,
    );
    expect(TesseractRequest.imagePointer, '/image');
    expect(TesseractRequest.descriptor.typeName, 'TesseractRequest');
    expect(request.copyWith(language: 'deu').language, 'deu');
    expect(TesseractRequestMockData.list(count: 2), hasLength(2));
    expect(TesseractRequestMockData.maybeSingle(seed: 1), isNotNull);

    // TesseractText + ops + companions
    const emptyText = TesseractText('');
    const wsText = TesseractText('   ');
    const helloText = TesseractText('hello');
    expect(emptyText.isEmpty, isTrue);
    expect(wsText.isEmpty, isFalse);
    expect(helloText.isEmpty, isFalse);
    expect(helloText.encode(), 'hello');
    expect(TesseractTextOps.decode(null).valueOrNull?.isEmpty, isTrue);
    expect(
      TesseractTextOps.decode('ok').valueOrNull,
      const TesseractText('ok'),
    );
    expect(TesseractTextOps.decode(42).errorOrNull?.code, 'malformed_value');
    expect(
      TesseractTextOps.decode(<String, Object?>{'text': 'x'}).errorOrNull?.code,
      'malformed_value',
    );
    expect(
      TesseractText.fromWire(
        helloText.toWire(),
        mode: ZorphyWireMode.strict,
      ).valueOrNull,
      helloText,
    );
    expect(TesseractText.fromJson(helloText.toJson()).valueOrNull, helloText);
    expect(helloText.copyWith(text: 'world').text, 'world');
    expect(TesseractTextFields.all, hasLength(1));
    expect(TesseractText.lenses.text.get(helloText), 'hello');
    expect(TesseractText.resolvePath('/text')?.get(helloText), 'hello');
    expect(TesseractText.textPointer, '/text');
    expect(TesseractText.descriptor.typeName, 'TesseractText');
    expect(TesseractTextMockData.single(seed: 0), isA<TesseractText>());
    expect(TesseractTextMockData.maybeSingle(seed: 0), isNotNull);
    expect(TesseractTextMockData.list(count: 2), hasLength(2));

    _logPass('REQ-01', 'Zorphy v3 domain archetypes, ops & companions');
  });

  test('REQ-02: Envelope, model store, lifecycle mixin & failure mapping', () async {
    final context = ZfaContext.root();

    // Model store defensive copy vs owned view
    final store = TesseractModelStore();
    final callerBuf = Uint8List.fromList(<int>[10, 20, 30]);
    final stored = store.retain('eng', callerBuf);
    callerBuf[0] = 99;
    expect(stored[0], 10);
    expect(store['eng']?[0], 10);
    expect(() => stored[0] = 7, throwsUnsupportedError);
    expect(store.length, 1);
    expect(store.contains('eng'), isTrue);
    expect(store.ids, contains('eng'));
    expect(store.release('eng'), isNotNull);
    expect(store.contains('eng'), isFalse);
    store.retainOwned('tur', Uint8List.fromList(<int>[1, 2]));
    expect(store.length, 1);
    store.clear();
    expect(store.length, 0);

    // Lifecycle mixin: load, empty rejection, cancel pre/in-flight, unload, dispose
    final adapter = _OfflineLifecyclePort();
    final loaded = await adapter.loadModel(
      id: 'eng',
      bytes: Uint8List.fromList(<int>[1, 2, 3]),
      context: context,
    );
    expect(loaded.valueOrNull, const TesseractModel(id: 'eng', byteLength: 3));
    expect(adapter.modelStore.contains('eng'), isTrue);

    final emptyLoad = await adapter.loadModel(
      id: 'empty',
      bytes: Uint8List(0),
      context: context,
    );
    expect(emptyLoad.errorOrNull?.code, 'empty_model');

    final preCancel = CancellationToken()..cancel();
    final preCancelled = await adapter.loadModel(
      id: 'cancelled',
      bytes: Uint8List.fromList(<int>[5]),
      context: ZfaContext.root(cancellation: preCancel),
    );
    expect(preCancelled.errorOrNull, isA<CancelledFailure>());
    expect(adapter.modelStore.contains('cancelled'), isFalse);

    final midCancel = CancellationToken();
    final midAdapter = _OfflineLifecyclePort(
      computePool: _CancellingPool(midCancel),
    );
    final midResult = await midAdapter.loadModel(
      id: 'mid',
      bytes: Uint8List.fromList(<int>[5]),
      context: ZfaContext.root(cancellation: midCancel),
    );
    expect(midResult.errorOrNull, isA<CancelledFailure>());
    expect(midAdapter.modelStore.contains('mid'), isFalse);

    await adapter.unloadModel(id: 'eng', context: context);
    expect(adapter.modelStore.contains('eng'), isFalse);
    await adapter.dispose();
    await adapter.dispose();
    expect(adapter.disposeCalls, 2);

    // Failure taxonomy mapping
    expect(
      tesseractAppFailure('OCR_TIMEOUT', 'slow'),
      isA<TimeoutFailure>().having((f) => f.code, 'code', 'OCR_TIMEOUT'),
    );
    expect(
      tesseractAppFailure('OCR_PROCESS_ERROR', 'died'),
      isA<InterruptedFailure>().having(
        (f) => f.isRetryable,
        'isRetryable',
        isTrue,
      ),
    );
    expect(
      tesseractAppFailure('PERMISSION_DENIED', 'no'),
      isA<PolicyDeniedFailure>(),
    );
    expect(
      tesseractAppFailure('TESSDATA_NOT_FOUND', 'missing'),
      isA<NotFoundFailure>(),
    );
    expect(
      tesseractAppFailure('AUTH_ERROR', 'token'),
      isA<UnauthenticatedFailure>(),
    );
    expect(tesseractAppFailure('SOCKET_ERROR', 'net'), isA<NetworkFailure>());
    expect(
      tesseractAppFailure('SOMETHING_ELSE', 'odd'),
      isA<UnexpectedFailure>().having((f) => f.code, 'code', 'SOMETHING_ELSE'),
    );

    // Envelope: normal, null, malformed, error override/fallthrough, transport, cancel
    final okEnv = TesseractPlatformEnvelope(
      invoke: (_, _) async => <String, Object?>{'text': 'hi'},
    );
    expect(
      (await okEnv.call(
        'extractText',
        const <String, Object?>{},
        context: context,
      )).valueOrNull?['text'],
      'hi',
    );
    expect(
      (await const TesseractPlatformEnvelope(
        invoke: _nullInvoke,
      ).call('ping', const <String, Object?>{}, context: context)).valueOrNull,
      isNull,
    );
    expect(
      (await TesseractPlatformEnvelope(
            invoke: (_, _) async => <String, Object?>{
              'error': <String, Object?>{'code': 'CUSTOM', 'message': 'm'},
            },
            mapNativeError: (code, msg) => code == 'CUSTOM'
                ? AppFailure.policyDenied(message: msg, code: code)
                : null,
          ).call('extractText', const <String, Object?>{}, context: context))
          .errorOrNull,
      isA<PolicyDeniedFailure>(),
    );
    expect(
      (await TesseractPlatformEnvelope(
            invoke: (_, _) async => <String, Object?>{
              'error': <String, Object?>{
                'code': 'TESSDATA_NOT_FOUND',
                'message': 'm',
              },
            },
            mapNativeError: (_, _) => null,
          ).call('extractText', const <String, Object?>{}, context: context))
          .errorOrNull,
      isA<NotFoundFailure>(),
    );
    expect(
      (await TesseractPlatformEnvelope(
            invoke: (_, _) => throw const SocketException('connection reset'),
          ).call('extractText', const <String, Object?>{}, context: context))
          .errorOrNull,
      isA<NetworkFailure>(),
    );

    var invokeCount = 0;
    final cancelEnv = TesseractPlatformEnvelope(
      invoke: (_, _) async {
        invokeCount++;
        return <String, Object?>{'text': 'should not run'};
      },
    );
    final cancelRes = await cancelEnv.call(
      'extractText',
      const <String, Object?>{},
      context: ZfaContext.root(cancellation: preCancel),
    );
    expect(cancelRes.errorOrNull, isA<CancelledFailure>());
    expect(invokeCount, 0);

    // Battle-test probe: timeout race where late response throws after deadline.
    final completer = Completer<Object?>();
    final timeoutEnv = TesseractPlatformEnvelope(
      invoke: (_, _) => completer.future,
      timeout: const Duration(milliseconds: 30),
    );
    final timeoutRes = await timeoutEnv.call(
      'extractText',
      const <String, Object?>{},
      context: context,
    );
    expect(timeoutRes.errorOrNull, isA<TimeoutFailure>());
    expect(timeoutRes.errorOrNull?.code, 'timeout');
    expect(timeoutRes.errorOrNull?.isRetryable, isTrue);
    completer.completeError(StateError('late failure after timeout'));
    await Future<void>.delayed(const Duration(milliseconds: 10));

    _logPass(
      'REQ-02',
      'Envelope, model store, lifecycle mixin & failure mapping',
    );
  });

  test(
    'REQ-03: TesseractPort, UnwiredTesseractPort, TesseractService & TesseractModule',
    () async {
      final context = ZfaContext.root();

      // Unwired module
      final unwiredModule = TesseractModule();
      expect(unwiredModule.id, 'zuraffa_tesseract');
      expect(unwiredModule.service, isNull);
      expect((await unwiredModule.start(context)).isOk, isTrue);
      final unwired = unwiredModule.service!;
      expect(
        (await unwired.supported(context)).errorOrNull?.code,
        'port_not_wired',
      );
      expect(
        (await unwired.port.loadModel(
          id: 'eng',
          bytes: Uint8List(1),
          context: context,
        )).errorOrNull?.code,
        'port_not_wired',
      );
      expect(
        (await unwired.port.recognize(
          modelId: 'eng',
          request: const TesseractRequest(image: 'a.png'),
          context: context,
        )).errorOrNull?.code,
        'port_not_wired',
      );
      expect(
        (await unwired.port.unloadModel(
          id: 'eng',
          context: context,
        )).errorOrNull?.code,
        'port_not_wired',
      );
      await unwiredModule.stop();
      await unwiredModule.stop();
      expect(unwiredModule.service, isNull);

      // Wired module lifecycle
      final port = _OfflineLifecyclePort();
      final module = TesseractModule(port: port);
      expect(module.service, isNull);
      await module.start(context);
      final service = module.service!;

      expect((await service.supported(context)).valueOrNull, isTrue);
      expect(
        (await service.recognize(
          modelId: 'eng',
          request: const TesseractRequest(image: '/tmp/a.png'),
          context: context,
        )).errorOrNull?.code,
        'not_loaded',
      );
      expect(port.recognizeCalls, 0);

      expect(
        (await service.loadModel(
          id: 'eng',
          bytes: Uint8List.fromList(<int>[1, 2, 3]),
          context: context,
        )).isOk,
        isTrue,
      );
      expect(
        (await service.loadModel(
          id: 'eng',
          bytes: Uint8List.fromList(<int>[4]),
          context: context,
        )).errorOrNull?.code,
        'already_loaded',
      );
      expect(
        (await service.recognize(
          modelId: 'eng',
          request: const TesseractRequest(image: '/tmp/a.png'),
          context: context,
        )).valueOrNull?.text,
        '[eng:eng] /tmp/a.png',
      );
      expect(port.recognizeCalls, 1);

      expect(
        (await service.unloadModel(id: 'eng', context: context)).isOk,
        isTrue,
      );
      expect(
        (await service.recognize(
          modelId: 'eng',
          request: const TesseractRequest(image: '/tmp/a.png'),
          context: context,
        )).errorOrNull?.code,
        'not_loaded',
      );
      await module.stop();
      expect(module.service, isNull);
      expect(port.disposeCalls, 1);

      // Failed unload keeps the model registered; cancelled loadedModels aborts.
      final stickyService = TesseractService(
        port: _OfflineLifecyclePort(failUnload: true),
      );
      await stickyService.loadModel(
        id: 'eng',
        bytes: Uint8List.fromList(<int>[1]),
        context: context,
      );
      final cancelledToken = CancellationToken()..cancel();
      expect(
        (await stickyService.loadedModels(
          ZfaContext.root(cancellation: cancelledToken),
        )).errorOrNull,
        isA<CancelledFailure>(),
      );
      final failedUnload = await stickyService.unloadModel(
        id: 'eng',
        context: context,
      );
      expect(failedUnload.errorOrNull?.code, 'unload_failed');
      expect((await stickyService.loadedModels(context)).valueOrNull, <String>{
        'eng',
      });

      _logPass(
        'REQ-03',
        'TesseractPort, UnwiredTesseractPort, TesseractService & TesseractModule',
      );
    },
  );

  // WORKAROUND(federated-plugin-endorsements): https://github.com/arrrrny/zuraffa_tesseract/issues/16 — .workarounds/federated-plugin-endorsements/workaround.md
  // Sibling adapters are not declared as Flutter plugin packages despite
  // default_package endorsements in zuraffa_tesseract/pubspec.yaml; construct
  // them directly over fake channels instead of relying on plugin registration.
  test('Federated sibling ports satisfy contract token offline', () async {
    final context = ZfaContext.root();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      androidTesseractMethodChannel,
      (MethodCall call) async => switch (call.method) {
        'isSupported' => <String, Object?>{'supported': true},
        'extractText' => 'federated ok',
        _ => null,
      },
    );

    final android = AndroidTesseractPort(channel: androidTesseractChannel());
    final darwin = DarwinTesseractPort(
      channel: DarwinTesseractChannel(
        invoke: (_, _) async => <String, Object?>{'text': 'darwin ok'},
      ),
    );
    final linux = LinuxTesseractPort(
      channel: LinuxTesseractChannel(
        invoke: (_, _) async => <String, Object?>{'text': 'linux ok'},
      ),
    );
    final web = WebTesseractPort(
      channel: webTesseractChannel(invoke: (_, _) async => 'web ok'),
    );

    for (final port in <TesseractPort>[android, darwin, linux, web]) {
      expect(port.verifyToken(), tesseractPlatformContractToken);
      final res = await port.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: 'https://example.com/x.png'),
        context: context,
      );
      expect(res.isOk, isTrue);
      await port.dispose();
    }

    stdout.writeln('ALL CHECKS PASSED');
  });
}

Object? _nullInvoke(String method, Map<String, Object?> args) => null;
