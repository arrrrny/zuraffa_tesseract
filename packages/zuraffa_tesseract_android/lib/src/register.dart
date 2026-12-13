import 'package:flutter/services.dart';

import 'android_tesseract_channel.dart';

/// The method channel the native Android plugin registers itself on.
const MethodChannel androidTesseractMethodChannel = MethodChannel(
  'tesseract_ocr',
);

/// Builds a channel over the default method-channel transport.
///
/// Wiring is explicit constructor injection: hand the returned channel to
/// `AndroidTesseractPort(channel: …)`. There is no service locator.
AndroidTesseractChannel androidTesseractChannel({Duration? timeout}) {
  return AndroidTesseractChannel(
    invoke: (String method, Map<String, Object?> args) async =>
        androidTesseractMethodChannel.invokeMethod<Object?>(method, args),
    timeout: timeout ?? const Duration(seconds: 30),
  );
}
