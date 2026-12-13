import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

/// A fake port: records calls and replays canned answers, so the facade's
/// lifecycle rules are tested without a platform.
class _FakePort implements TesseractPort {
  _FakePort({this.supported = true, this.failLoad = false});

  bool supported;
  bool failLoad;
  int loadCalls = 0;
  int recognizeCalls = 0;
  int unloadCalls = 0;
  TesseractRequest? lastRequest;

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      Ok(supported);

  @override
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async {
    loadCalls++;
    if (failLoad) {
      return Result.err(
        AppFailure.unexpected(
          message: 'the engine rejected the model',
          code: 'load_failed',
        ),
      );
    }
    return Ok(TesseractModel(id: id, byteLength: bytes.lengthInBytes));
  }

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async {
    recognizeCalls++;
    lastRequest = request;
    return Ok(TesseractText('text for $modelId at ${request.image}'));
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async {
    unloadCalls++;
    return const Ok<void, AppFailure>(null);
  }
}

void main() {
  final context = ZfaContext.root();

  group('TesseractService', () {
    test('supported delegates to the port', () async {
      final service = TesseractService(port: _FakePort(supported: false));
      final result = await service.supported(context);
      expect(result.valueOrNull, isFalse);
    });

    test('loadModel registers the model and rejects a double load', () async {
      final port = _FakePort();
      final service = TesseractService(port: port);

      final model = await service.loadModel(
        id: 'eng',
        bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
        context: context,
      );

      expect(model.valueOrNull?.id, 'eng');
      expect(model.valueOrNull?.byteLength, 4);
      expect(service.loadedModels, <String>{'eng'});
      expect(port.loadCalls, 1);

      final doubleLoad = await service.loadModel(
        id: 'eng',
        bytes: Uint8List(4),
        context: context,
      );
      expect(doubleLoad.errorOrNull?.code, 'already_loaded');
      expect(port.loadCalls, 1, reason: 'the port is not called twice');
    });

    test('recognize forwards the request and decodes the text', () async {
      final port = _FakePort();
      final service = TesseractService(port: port);
      await service.loadModel(id: 'eng', bytes: Uint8List(2), context: context);

      final result = await service.recognize(
        modelId: 'eng',
        request: TesseractRequest(
          image: '/tmp/shot.png',
          language: 'eng+tur',
          options: const <String, String>{'preserve_interword_spaces': '1'},
        ),
        context: context,
      );

      expect(result.valueOrNull?.text, contains('text for eng'));
      expect(port.lastRequest?.language, 'eng+tur');
      expect(port.lastRequest?.options['preserve_interword_spaces'], '1');
      expect(port.lastRequest?.encode()['imagePath'], '/tmp/shot.png');
    });

    test('recognize before load is a typed failure, not a port call', () async {
      final port = _FakePort();
      final service = TesseractService(port: port);

      final result = await service.recognize(
        modelId: 'eng',
        request: const TesseractRequest(image: '/tmp/shot.png'),
        context: context,
      );

      expect(result.errorOrNull?.code, 'not_loaded');
      expect(result.errorOrNull?.isRetryable, isFalse);
      expect(port.recognizeCalls, 0);
    });

    test('unloadModel releases the id so it can be loaded again', () async {
      final port = _FakePort();
      final service = TesseractService(port: port);
      await service.loadModel(id: 'eng', bytes: Uint8List(1), context: context);

      final unloaded = await service.unloadModel(id: 'eng', context: context);

      expect(unloaded.isOk, isTrue);
      expect(service.loadedModels, isEmpty);
      expect(port.unloadCalls, 1);

      await service.loadModel(id: 'eng', bytes: Uint8List(1), context: context);
      expect(port.loadCalls, 2);
    });

    test('a port failure propagates unchanged', () async {
      final service = TesseractService(port: _FakePort(failLoad: true));

      final result = await service.loadModel(
        id: 'eng',
        bytes: Uint8List(1),
        context: context,
      );

      expect(result.errorOrNull?.code, 'load_failed');
      expect(service.loadedModels, isEmpty);
    });

    test('TesseractText decodes null as empty and rejects non-strings', () {
      expect(TesseractText.decode(null).valueOrNull?.isEmpty, isTrue);
      expect(TesseractText.decode('hello').valueOrNull?.text, 'hello');
      expect(TesseractText.decode(42).errorOrNull?.code, 'malformed_value');
    });
  });

  group('TesseractModule', () {
    test(
      'start builds the service and stop releases it idempotently',
      () async {
        final module = TesseractModule(port: _FakePort());
        expect(module.id, 'zuraffa_tesseract');
        expect(module.service, isNull);

        final started = await module.start(context);
        expect(started.isOk, isTrue);
        expect(module.service, isNotNull);
        expect((await module.service!.supported(context)).valueOrNull, isTrue);

        await module.stop();
        await module.stop();
        expect(module.service, isNull);
      },
    );

    test(
      'without an injected port every call surfaces port_not_wired',
      () async {
        final module = TesseractModule();
        await module.start(context);

        final result = await module.service!.supported(context);

        expect(result.errorOrNull?.code, 'port_not_wired');
      },
    );
  });
}
