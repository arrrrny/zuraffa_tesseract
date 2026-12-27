# zuraffa_tesseract_android Example

Offline verification suite exercising `AndroidTesseractChannel`,
`AndroidTesseractPort`, `androidTesseractMethodChannel`, and
`androidTesseractChannel` over a mocked `'tesseract_ocr'` method channel.

## Run

```bash
cd packages/zuraffa_tesseract_android/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --concurrency=2 test/example_verification_test.dart
```

## Coverage Matrix

| Req ID | Feature Area | Public Surface | Core Assertions |
| ------ | ------------ | -------------- | --------------- |
| REQ-05 | Android Tesseract4Android adapter offline | `AndroidTesseractChannel`, `AndroidTesseractPort`, `androidTesseractMethodChannel`, `androidTesseractChannel` | Channel name `'tesseract_ocr'`, bare-string `extractText` unwrap, `verifyToken()`, cancelled context abort, unexpected int -> `malformed_response`, error mapping |

## Known Gaps & Workarounds

None recorded.
