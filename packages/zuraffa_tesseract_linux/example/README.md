# zuraffa_tesseract_linux Example

Offline verification suite exercising `LinuxTesseractChannel`,
`LinuxTesseractPort`, `linuxTesseractMethodChannel`, and
`linuxTesseractChannel` over a mocked `'tesseract_ocr'` method channel.

## Run

```bash
cd packages/zuraffa_tesseract_linux/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --concurrency=2 test/example_verification_test.dart
```

## Coverage Matrix

| Req ID | Feature Area | Public Surface | Core Assertions |
| ------ | ------------ | -------------- | --------------- |
| REQ-07 | Linux adapter offline | `LinuxTesseractChannel`, `LinuxTesseractPort`, `linuxTesseractMethodChannel`, `linuxTesseractChannel` | Channel name `'tesseract_ocr'`, `verifyToken()`, full lifecycle, Vision rejection, error normalization, idempotent `dispose()` |

## Known Gaps & Workarounds

None recorded.
