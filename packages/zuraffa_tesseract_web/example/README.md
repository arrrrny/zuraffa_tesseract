# zuraffa_tesseract_web Example

Offline verification suite exercising `webTesseractChannel`,
`WebTesseractChannel`, and `WebTesseractPort` via an injected fake transport
covering `blob:`, `data:`, and `https:` image references.

## Run

```bash
cd packages/zuraffa_tesseract_web/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --concurrency=2 test/example_verification_test.dart
```

## Coverage Matrix

| Req ID | Feature Area | Public Surface | Core Assertions |
| ------ | ------------ | -------------- | --------------- |
| REQ-07 | Web adapter offline | `webTesseractChannel`, `WebTesseractChannel`, `WebTesseractPort` | `verifyToken()`, `blob:`/`data:`/`https:` image URLs, cancelled context, Vision rejection, error normalization, idempotent `dispose()` |

## Known Gaps & Workarounds

None recorded.
