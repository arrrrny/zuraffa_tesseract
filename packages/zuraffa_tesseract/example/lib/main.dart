import 'dart:async';
import 'dart:typed_data';

// Compatibility with Flutter >=3.41.0 (material_ui split landed in 3.47).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

void main() {
  runApp(const TesseractExampleApp());
}

/// An offline fake [TesseractPort] so the interactive example runs with no
/// native traineddata files or network access.
class DemoTesseractPort extends TesseractPort with TesseractModelLifecycle {
  DemoTesseractPort({TesseractModelStore? models, ZfaComputePool? computePool})
    : modelStore = models ?? TesseractModelStore(),
      computePool = computePool ?? const InlineComputePool();

  @override
  final TesseractModelStore modelStore;

  @override
  final ZfaComputePool computePool;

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
    final abort = context.abortFailure;
    if (abort != null) return Result.err(abort);
    final payload = request.encode();
    final rawText =
        'Offline OCR [$modelId] engine=${payload['engine']} '
        'lang=${payload['language']} image=${payload['imagePath']}';
    return TesseractTextOps.decode(rawText);
  }
}

/// Interactive demo app exercising [TesseractModule], [TesseractService],
/// [TesseractModel], [TesseractRequest], and [TesseractText] offline.
class TesseractExampleApp extends StatelessWidget {
  const TesseractExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zuraffa Tesseract Example',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TesseractDemoPage(),
    );
  }
}

class TesseractDemoPage extends StatefulWidget {
  const TesseractDemoPage({super.key});

  @override
  State<TesseractDemoPage> createState() => _TesseractDemoPageState();
}

class _TesseractDemoPageState extends State<TesseractDemoPage> {
  final TesseractModule _module = TesseractModule(port: DemoTesseractPort());
  final ZfaContext _context = ZfaContext.root();
  TesseractEngine _engine = TesseractEngine.tesseract;
  String _language = 'eng+tur';
  String _status = 'Module stopped. Tap Load Model to start.';
  String _recognizedText = '';
  Set<String> _loadedModels = const <String>{};

  @override
  void initState() {
    super.initState();
    unawaited(_startModule());
  }

  @override
  void dispose() {
    unawaited(_module.stop());
    super.dispose();
  }

  Future<void> _startModule() async {
    final started = await _module.start(_context);
    if (!mounted) return;
    setState(() {
      _status = started.isOk
          ? 'Module started (${_module.id}). Ready to load model.'
          : 'Start failed: ${started.errorOrNull?.code}';
    });
  }

  Future<void> _loadModel() async {
    final service = _module.service;
    if (service == null) return;
    final bytes = Uint8List.fromList(<int>[0x54, 0x45, 0x53, 0x53]);
    final result = await service.loadModel(
      id: 'eng',
      bytes: bytes,
      context: _context,
    );
    final models = await service.loadedModels(_context);
    if (!mounted) return;
    setState(() {
      _loadedModels = models.valueOrNull ?? const <String>{};
      _status = switch (result) {
        Ok(:final value) => 'Loaded ${value.id} (${value.byteLength} bytes).',
        Err(:final failure) =>
          'Load failed [${failure.code}]: ${failure.message}',
      };
    });
  }

  Future<void> _recognize() async {
    final service = _module.service;
    if (service == null) return;
    final request = TesseractRequest.fromTrusted(
      image: '/assets/sample_invoice.png',
      language: _language,
      engine: _engine,
      options: const <String, String>{'preserve_interword_spaces': '1'},
    );
    final result = await service.recognize(
      modelId: 'eng',
      request: request,
      context: _context,
    );
    if (!mounted) return;
    setState(() {
      switch (result) {
        case Ok(:final value):
          _recognizedText = value.text;
          _status =
              'Recognized (empty=${value.isEmpty}, usesVision=${request.usesVision}).';
        case Err(:final failure):
          _recognizedText = '';
          _status = 'Recognize failed [${failure.code}]: ${failure.message}';
      }
    });
  }

  Future<void> _unloadModel() async {
    final service = _module.service;
    if (service == null) return;
    final result = await service.unloadModel(id: 'eng', context: _context);
    final models = await service.loadedModels(_context);
    if (!mounted) return;
    setState(() {
      _loadedModels = models.valueOrNull ?? const <String>{};
      _status = switch (result) {
        Ok() => 'Unloaded model "eng".',
        Err(:final failure) =>
          'Unload failed [${failure.code}]: ${failure.message}',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zuraffa Tesseract OCR Demo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Status: $_status'),
            const SizedBox(height: 8),
            Text('Loaded models: ${_loadedModels.join(', ')}'),
            const SizedBox(height: 16),
            DropdownButton<TesseractEngine>(
              value: _engine,
              items: TesseractEngine.values
                  .map(
                    (engine) => DropdownMenuItem<TesseractEngine>(
                      value: engine,
                      child: Text(engine.wireValue),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _engine = value);
              },
            ),
            TextFormField(
              initialValue: _language,
              decoration: const InputDecoration(labelText: 'Language codes'),
              onChanged: (value) => _language = value,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ElevatedButton(
                  onPressed: _loadModel,
                  child: const Text('Load Model'),
                ),
                ElevatedButton(
                  onPressed: _recognize,
                  child: const Text('Recognize'),
                ),
                OutlinedButton(
                  onPressed: _unloadModel,
                  child: const Text('Unload Model'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_recognizedText.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(_recognizedText),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
