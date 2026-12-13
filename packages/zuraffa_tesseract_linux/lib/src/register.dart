import 'package:flutter/services.dart';

import 'linux_tesseract_channel.dart';

/// The method channel the native Linux plugin registers itself on.
const MethodChannel linuxTesseractMethodChannel = MethodChannel(
  'tesseract_ocr',
);

/// Builds a channel over the default method-channel transport.
///
/// Wiring is explicit constructor injection: hand the returned channel to
/// `LinuxTesseractPort(channel: …)`. There is no service locator.
LinuxTesseractChannel linuxTesseractChannel({Duration? timeout}) {
  return LinuxTesseractChannel(
    invoke: (String method, Map<String, Object?> args) async =>
        linuxTesseractMethodChannel.invokeMethod<Object?>(method, args),
    timeout: timeout ?? const Duration(seconds: 30),
  );
}
