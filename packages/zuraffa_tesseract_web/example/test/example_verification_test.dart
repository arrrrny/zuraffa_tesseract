import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_web/zuraffa_tesseract_web.dart';

void main() {
  test('REQ-07: Web adapter offline verification', () async {
    final context = ZfaContext.root();
    final seenImages = <String>[];

    final port = WebTesseractPort(
      channel: webTesseractChannel(
        invoke: (method, args) async {
          expect(method, 'extractText');
          final image = args['imagePath']! as String;
          seenImages.add(image);
          return 'web:$image';
        },
      ),
    );
    expect(port.verifyToken(), tesseractPlatformContractToken);
    expect((await port.isSupported(context)).valueOrNull, isTrue);

    final cancelled = ZfaContext.root(
      cancellation: CancellationToken()..cancel(),
    );
    expect(
      (await port.isSupported(cancelled)).errorOrNull,
      isA<CancelledFailure>(),
    );

    final loaded = await port.loadModel(
      id: 'eng',
      bytes: Uint8List.fromList(<int>[1, 2, 3]),
      context: context,
    );
    expect(loaded.valueOrNull, const TesseractModel(id: 'eng', byteLength: 3));

    for (final imageUrl in const <String>[
      'blob:https://example.com/1234',
      'data:image/png;base64,iVBORw0KGgo=',
      'https://example.com/receipt.png',
    ]) {
      final result = await port.recognize(
        modelId: 'eng',
        request: TesseractRequest(image: imageUrl),
        context: context,
      );
      expect(result.valueOrNull?.text, 'web:$imageUrl');
    }
    expect(seenImages, hasLength(3));

    // Vision engine is rejected before touching the JS transport.
    final errPort = WebTesseractPort(
      channel: WebTesseractChannel(
        invoke: (_, _) async => <String, Object?>{
          'error': <String, Object?>{
            'code': 'TESSDATA_NOT_FOUND',
            'message': 'missing wasm traineddata',
          },
        },
      ),
    );
    expect(
      (await errPort.recognize(
        modelId: 'eng',
        request: const TesseractRequest(
          image: 'https://example.com/receipt.png',
          engine: TesseractEngine.vision,
        ),
        context: context,
      )).errorOrNull?.code,
      'unsupported_engine',
    );
    expect(
      (await errPort.recognize(
        modelId: 'eng',
        request: const TesseractRequest(
          image: 'https://example.com/receipt.png',
        ),
        context: context,
      )).errorOrNull,
      isA<NotFoundFailure>(),
    );

    expect((await port.unloadModel(id: 'eng', context: context)).isOk, isTrue);
    await port.dispose();
    await port.dispose();
    expect(port.modelStore.length, 0);

    stdout.writeln('[PASS] REQ-07 (web): Web adapter offline');
    stdout.writeln('ALL CHECKS PASSED');
  });
}
