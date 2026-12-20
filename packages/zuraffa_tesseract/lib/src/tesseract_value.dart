import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'tesseract_failure.dart';

part 'tesseract_value.zorphy.dart';

/// A recognized text result crossing the platform boundary.
///
/// The channel transports the text as a single string value; the archetype
/// keeps the empty-result case explicit so an adapter can tell "the engine
/// ran and found nothing" from "the engine failed". [TesseractTextOps]
/// carries the decode/encode behavior Zorphy does not generate.
@ZorphyValue()
class $TesseractText {
  const $TesseractText(this.text);

  final String text;
}

/// The behavior of a [TesseractText] the archetype does not carry.
extension TesseractTextOps on TesseractText {
  /// Whether the engine produced no text at all.
  bool get isEmpty => text.isEmpty;

  /// Encodes this result into the primitive representation transported
  /// over the platform channel.
  Object encode() => text;

  /// Decodes a channel payload into a [TesseractText].
  ///
  /// Null decodes as the empty result; anything that is not a string is a
  /// typed `malformed_value` failure rather than an exception.
  static Result<TesseractText, AppFailure> decode(Object? raw) {
    if (raw == null) {
      return Ok<TesseractText, AppFailure>(TesseractText(''));
    }
    if (raw is String) {
      return Ok<TesseractText, AppFailure>(TesseractText(raw));
    }
    return Err<TesseractText, AppFailure>(
      tesseractAppFailure(
        'malformed_value',
        'Cannot decode "$raw" into a TesseractText.',
      ),
    );
  }
}
