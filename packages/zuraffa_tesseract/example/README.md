# zuraffa_tesseract Example

Offline, deterministic Flutter example and verification suite covering the
`zuraffa_tesseract` app-facing package and all federated sibling adapters.

## Run

```bash
cd packages/zuraffa_tesseract/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --concurrency=2 test/example_verification_test.dart
```

## Coverage Matrix

| Req ID | Feature Area | Public Surface | Core Assertions |
| ------ | ------------ | -------------- | --------------- |
| REQ-01 | Zorphy v3 domain archetypes, ops & companions | `TesseractEngine`, `TesseractModel`, `TesseractRequest`, `TesseractRequestOps`, `TesseractText`, `TesseractTextOps` (+ companions) | Wire round-trips, `fromTrusted` snapshot isolation, `encode`/`usesVision`/`decode`/`isEmpty`, lenses, fields & mocks |
| REQ-02 | Envelope, model store, lifecycle mixin & failure mapping | `TesseractModelStore`, `TesseractModelLifecycle`, `tesseractAppFailure`, `TesseractPlatformEnvelope`, `ChannelInvoke`, `AppFailureMapper` | Defensive copy immutability, pre/in-flight cancellation, timeout race with late error, native code taxonomy |
| REQ-03 | Port, unwired fallback, service & module | `TesseractPort`, `UnwiredTesseractPort`, `TesseractService`, `TesseractModule` | `port_not_wired`, `not_loaded`, `already_loaded`, idempotent `stop()`/`dispose()` |

## Known Gaps & Workarounds

- **Endorsed plugin mismatch** — [arrrrny/zuraffa_tesseract#16](https://github.com/arrrrny/zuraffa_tesseract/issues/16) (tracked in `.workarounds/federated-plugin-endorsements/workaround.md`): `zuraffa_tesseract/pubspec.yaml` endorses `_android`, `_darwin`, `_linux`, and `_web` as `default_package`, but none declare `flutter.plugin`, causing Flutter plugin-resolution warnings on `flutter test`. The example wires and verifies every sibling directly via fake channels.
