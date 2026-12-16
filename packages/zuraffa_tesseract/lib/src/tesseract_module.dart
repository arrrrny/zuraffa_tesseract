import 'package:zuraffa_core/zuraffa_core.dart';

import 'tesseract_port.dart';
import 'tesseract_service.dart';

/// The composition unit for the zuraffa_tesseract capability.
///
/// It is a [ZfaModule], not a service locator: the capability port is
/// constructor-injected, and the module only owns the lifecycle of the
/// facade built over it. [start] builds the service after store hydration;
/// [stop] releases it and is idempotent.
class TesseractModule extends ZfaModule {
  final TesseractPort _port;
  TesseractService? _service;

  TesseractModule({TesseractPort? port})
    : _port = port ?? const UnwiredTesseractPort();

  /// The facade built by [start], or null before startup / after [stop].
  TesseractService? get service => _service;

  @override
  String get id => 'zuraffa_tesseract';

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    _service = TesseractService(port: _port);
    return const Ok<void, AppFailure>(null);
  }

  /// Releases the facade and disposes the injected platform port.
  ///
  /// The port is a [ZfaPlatformPort], so its [ZfaPlatformPort.dispose] is what
  /// releases native handles and persisted traineddata. Clearing [_service]
  /// first makes a second [stop] a no-op, and the port's own dispose is
  /// idempotent by contract.
  @override
  Future<void> stop() async {
    final service = _service;
    _service = null;
    if (service != null) await service.port.dispose();
  }
}
