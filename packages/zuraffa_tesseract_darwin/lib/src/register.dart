import 'package:flutter/services.dart';

import 'darwin_tesseract_channel.dart';

/// The method channel the native Darwin plugin registers itself on.
const MethodChannel darwinTesseractMethodChannel = MethodChannel(
  'tesseract_ocr',
);

/// Builds a channel over the default method-channel transport.
///
/// Wiring is explicit constructor injection: hand the returned channel to
/// `DarwinTesseractPort(channel: …)`. There is no service locator.
DarwinTesseractChannel darwinTesseractChannel({Duration? timeout}) {
  return DarwinTesseractChannel(
    invoke: (String method, Map<String, Object?> args) async =>
        darwinTesseractMethodChannel.invokeMethod<Object?>(method, args),
    timeout: timeout ?? const Duration(seconds: 30),
  );
}
