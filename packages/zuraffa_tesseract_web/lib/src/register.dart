import 'web_tesseract_channel.dart';

/// Builds a channel over the injected web transport.
///
/// A browser has no method channel, so the caller supplies the JS interop
/// [invoke]. Wiring is explicit constructor injection: hand the returned
/// channel to `WebTesseractPort(channel: …)`. There is no service locator.
WebTesseractChannel webTesseractChannel({
  required Future<Object?> Function(String method, Map<String, Object?> args)
  invoke,
  Duration? timeout,
}) {
  return WebTesseractChannel(
    invoke: invoke,
    timeout: timeout ?? const Duration(seconds: 30),
  );
}
