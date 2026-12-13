import 'package:zuraffa_core/zuraffa_core.dart';

import 'tesseract_port.dart';
import 'tesseract_service.dart';

/// The composition unit for the zuraffa_tesseract capability.
///
/// It is a [ZfaModule], not a service locator: the capability port is
/// constructor-injected, and the module only owns the lifecycle of the
/// facade built over it. [start] builds the service after store hydration;
/// [stop] releases it and is idempotent.
class TesseractModule implements ZfaModule {
  final TesseractPort _port;
  TesseractService? _service;

  TesseractModule({TesseractPort? port})
    : _port = port ?? const UnwiredTesseractPort();

  /// The facade built by [start], or null before startup / after [stop].
  TesseractService? get service => _service;

  @override
  String get id => 'zuraffa_tesseract';

  @override
  Set<String> get dependsOn => const <String>{};

  @override
  void registerDescriptors(ZfaTypeRegistry registry) {}

  @override
  void configure(ZfaBootstrapBuilder builder) {}

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    _service = TesseractService(port: _port);
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<void> stop() async {
    _service = null;
  }
}
