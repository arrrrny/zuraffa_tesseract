# zuraffa_tesseract_platform_interface Example

Pure-Dart contract and token verification runner with zero Flutter imports.

## Run

```bash
cd packages/zuraffa_tesseract_platform_interface/example
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run bin/zuraffa_tesseract_platform_interface_example.dart
```

## Coverage Matrix

| Req ID | Feature Area | Public Surface | Core Assertions |
| ------ | ------------ | -------------- | --------------- |
| REQ-04 | Platform contract & token verification | `TesseractPlatformPort`, `tesseractPlatformContractToken` | `verifyToken()` matches contract token verbatim; stale token detectable; pure Dart |

## Known Gaps & Workarounds

None recorded.
