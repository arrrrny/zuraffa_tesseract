# zuraffa_tesseract_darwin Example

Offline verification suite exercising `DarwinTesseractChannel`,
`DarwinTesseractPort`, `darwinTesseractMethodChannel`, and
`darwinTesseractChannel` over a mocked `'tesseract_ocr'` method channel.

## Run

```bash
cd packages/zuraffa_tesseract_darwin/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --concurrency=2 test/example_verification_test.dart
```

## Coverage Matrix

| Req ID | Feature Area | Public Surface | Core Assertions |
| ------ | ------------ | -------------- | --------------- |
| REQ-06 | Darwin (iOS + macOS) SwiftyTesseract adapter offline | `DarwinTesseractChannel`, `DarwinTesseractPort`, `darwinTesseractMethodChannel`, `darwinTesseractChannel` | Channel name `'tesseract_ocr'`, `verifyToken()`, full lifecycle, native error normalization, idempotent double `dispose()` |

## Known Gaps & Workarounds

None recorded.
