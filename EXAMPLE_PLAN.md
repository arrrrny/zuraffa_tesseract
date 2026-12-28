---
schema_version: 1
repo: arrrrny/zuraffa_tesseract
layout: federated-plugin
primary_package: zuraffa_tesseract@8.0.0-dev.58
generated_from_commit: 9f0d914
existing_example_status: missing
packages:
  - name: zuraffa_tesseract
    path: packages/zuraffa_tesseract
    kind: flutter
    example_dir: packages/zuraffa_tesseract/example
    entrypoint: packages/zuraffa_tesseract/example/lib/main.dart
  - name: zuraffa_tesseract_platform_interface
    path: packages/zuraffa_tesseract_platform_interface
    kind: dart
    example_dir: packages/zuraffa_tesseract_platform_interface/example
    entrypoint: packages/zuraffa_tesseract_platform_interface/example/bin/zuraffa_tesseract_platform_interface_example.dart
  - name: zuraffa_tesseract_android
    path: packages/zuraffa_tesseract_android
    kind: flutter
    example_dir: packages/zuraffa_tesseract_android/example
    entrypoint: packages/zuraffa_tesseract_android/example/test/example_verification_test.dart
  - name: zuraffa_tesseract_darwin
    path: packages/zuraffa_tesseract_darwin
    kind: flutter
    example_dir: packages/zuraffa_tesseract_darwin/example
    entrypoint: packages/zuraffa_tesseract_darwin/example/test/example_verification_test.dart
  - name: zuraffa_tesseract_linux
    path: packages/zuraffa_tesseract_linux
    kind: flutter
    example_dir: packages/zuraffa_tesseract_linux/example
    entrypoint: packages/zuraffa_tesseract_linux/example/test/example_verification_test.dart
  - name: zuraffa_tesseract_web
    path: packages/zuraffa_tesseract_web
    kind: flutter
    example_dir: packages/zuraffa_tesseract_web/example
    entrypoint: packages/zuraffa_tesseract_web/example/test/example_verification_test.dart
total_requirements: 7
---

# Example Plan — zuraffa_tesseract

## 1. Package Mission, Ecosystem Role & Repo Rules

- **Mission**: Tesseract OCR abstraction for the Zuraffa ecosystem providing a pure-Dart `TesseractPort`, a lifecycle-enforcing `TesseractService`, a shared `TesseractPlatformEnvelope` with `ZfaContext` deadline/cancellation enforcement, persisted `TesseractModelStore`, and federated adapters wrapping `package:tesseract_ocr` across Android, Darwin (iOS + macOS), Linux, and Web.
- **Ecosystem role**: Federated plugin workspace (`zuraffa_tesseract_workspace`, private root at `.`, **version line `8.0.0-dev.58`** — note: lags behind the `8.0.0-dev.66` line of the other federated plugin repos; Dart SDK `^3.11.0`). Contains 6 publishable packages: app-facing `zuraffa_tesseract` (plugin), `zuraffa_tesseract_platform_interface` (marked `plugin: true`, kernel-only `zuraffa_core` dep), and 4 platform adapters (`_android`, `_darwin`, `_linux`, `_web`, `plugin: false` because they wrap `tesseract_ocr` via `MethodChannel('tesseract_ocr')` with no native sources of their own).
- **Package & barrel inventory**:
  - `zuraffa_tesseract` (`packages/zuraffa_tesseract`) — barrel: `lib/zuraffa_tesseract.dart` (16 primary symbols + 12 Zorphy companions across 3 parents; re-exports `zuraffa_tesseract_platform_interface.dart`).
  - `zuraffa_tesseract_platform_interface` (`packages/zuraffa_tesseract_platform_interface`) — barrel: `lib/zuraffa_tesseract_platform_interface.dart` (2 primary symbols).
  - `zuraffa_tesseract_android` (`packages/zuraffa_tesseract_android`) — barrel: `lib/zuraffa_tesseract_android.dart` (4 primary symbols).
  - `zuraffa_tesseract_darwin` (`packages/zuraffa_tesseract_darwin`) — barrel: `lib/zuraffa_tesseract_darwin.dart` (4 primary symbols).
  - `zuraffa_tesseract_linux` (`packages/zuraffa_tesseract_linux`) — barrel: `lib/zuraffa_tesseract_linux.dart` (4 primary symbols).
  - `zuraffa_tesseract_web` (`packages/zuraffa_tesseract_web`) — barrel: `lib/zuraffa_tesseract_web.dart` (3 primary symbols).
  - CLI executables: none (`executables: []`, `bin_files: []` across all 6 packages).
- **Mandatory repo rules** (from `AGENTS.md`, `README.md`, and `~/.agents/AGENTS.md`):
  - Zorphy/zfa CLI generation rule: `TesseractModel`, `TesseractRequest`, and `TesseractText` are Zorphy v3 `@ZorphyValue()` archetypes with `*.zorphy.dart` parts; custom helpers live in `TesseractRequestOps` / `TesseractTextOps`. Regenerate with `dart run build_runner build` / `zorphy build`; never hand-edit `*.zorphy.dart`.
  - Context & failure boundary: every method accepts `ZfaContext` and returns `Result<T, AppFailure>`; raw exceptions never cross the boundary; `TesseractPlatformEnvelope` guarantees single completion even on timeout races.
  - Lifecycle enforcement: `TesseractService` rejects double `loadModel` with `already_loaded` and `recognize` before load with `not_loaded` before touching the channel.
  - Test concurrency cap: `flutter test --concurrency=2` and `dart test -j 2`.
  - Quality gates: `api.txt` goldens committed in all 6 packages, `zfa proof check`, `zci manifest-check --profile federated-plugin`, and `./scripts/local_ci.sh`.
  - Spelling rule: GitHub owner is `arrrrny` (exactly four `r`s).

## 2. Current Example Audit & Pub.dev Compliance Gap

> **COMPLETE EXAMPLE ABSENCE (0 `example/` directories and 0 Dart files in ALL sibling packages)**: Neither the workspace root nor ANY of the 6 publishable packages under `packages/` has an `example/` directory at all (`exists: false` across all 7 locations). No `example/pubspec.yaml`, no `example/README.md`, no runnable demo, and no verification test exist anywhere in the repository.

| Check | Current State | Required Target | Gap? |
| ----- | ------------- | --------------- | ---- |
| Example directory location | **Missing everywhere** (no root `example/` and no `packages/*/example/` in ALL 6 siblings) | Pub.dev-discoverable `example/` inside each of the 6 publishable packages | **Yes (Critical)** |
| `example/pubspec.yaml` | Missing in all 6 packages | `publish_to: none` + local `path:` dependency to working copy | **Yes** |
| `example/README.md` | Missing in all 6 packages | Full feature × surface × assertion table + offline run commands | **Yes** |
| Entrypoint (`lib/main.dart` / `bin/*_example.dart`) | Missing in all 6 packages (0 lines) | Self-verifying runnable demos exiting non-zero on failure | **Yes** |
| Headless verification test (Flutter/plugins) | Missing in all 6 packages | `example/test/example_verification_test.dart` passing under `flutter test --concurrency=2` | **Yes** |
| Primary API coverage | **0 / 33** primary symbols across all 6 barrels (`0 / 16` app-facing, `0 / 2` platform interface, `0 / 15` across 4 adapters) | 100% of primary and Zorphy companion symbols | **Yes** |

### Federated Package Audit Table

| Publishable Package | Path | Example Dir | Current Dart Files | Barrels | How Exercised in Plan |
| ------------------- | ---- | ----------- | ------------------ | ------- | --------------------- |
| `zuraffa_tesseract` | `packages/zuraffa_tesseract` | `packages/zuraffa_tesseract/example` | 0 (dir missing) | `zuraffa_tesseract.dart` | Flutter app + `example_verification_test.dart` (`REQ-01..REQ-03`) |
| `zuraffa_tesseract_platform_interface` | `packages/zuraffa_tesseract_platform_interface` | `packages/zuraffa_tesseract_platform_interface/example` | 0 (dir missing) | `zuraffa_tesseract_platform_interface.dart` | Pure-Dart runnable script verifying contract token (`REQ-04`) |
| `zuraffa_tesseract_android` | `packages/zuraffa_tesseract_android` | `packages/zuraffa_tesseract_android/example` | 0 (dir missing) | `zuraffa_tesseract_android.dart` | Headless `flutter test` with fake `ChannelInvoke` + `TestDefaultBinaryMessengerBinding` on `'tesseract_ocr'` (`REQ-05`) |
| `zuraffa_tesseract_darwin` | `packages/zuraffa_tesseract_darwin` | `packages/zuraffa_tesseract_darwin/example` | 0 (dir missing) | `zuraffa_tesseract_darwin.dart` | Headless `flutter test` with fake `ChannelInvoke` + `TestDefaultBinaryMessengerBinding` on `'tesseract_ocr'` (`REQ-06`) |
| `zuraffa_tesseract_linux` | `packages/zuraffa_tesseract_linux` | `packages/zuraffa_tesseract_linux/example` | 0 (dir missing) | `zuraffa_tesseract_linux.dart` | Headless `flutter test` with fake `ChannelInvoke` + `TestDefaultBinaryMessengerBinding` on `'tesseract_ocr'` (`REQ-07`) |
| `zuraffa_tesseract_web` | `packages/zuraffa_tesseract_web` | `packages/zuraffa_tesseract_web/example` | 0 (dir missing) | `zuraffa_tesseract_web.dart` | Headless `flutter test` with fake `ChannelInvoke` (`REQ-07`) |

## 3. Execution & Verification Harness

Exact commands `package-example-build` must run to bootstrap, analyze, format, and verify every package example offline and deterministically:

```bash
# App-facing primary pub.dev example
cd packages/zuraffa_tesseract/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --concurrency=2 test/example_verification_test.dart

# Platform interface pure-Dart example
cd ../../zuraffa_tesseract_platform_interface/example
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run bin/zuraffa_tesseract_platform_interface_example.dart

# All 4 federated adapters (Android / Darwin / Linux / Web — offline fake channel)
for pkg in zuraffa_tesseract_android zuraffa_tesseract_darwin zuraffa_tesseract_linux zuraffa_tesseract_web; do
  cd "../../$pkg/example"
  flutter pub get
  dart format --output=none --set-exit-if-changed .
  flutter analyze --fatal-infos
  flutter test --concurrency=2 test/example_verification_test.dart
done
```

- **Exit-code & output contract**: Prints `[PASS] REQ-XX: <title>` for each requirement, `[WORKAROUND arrrrny/<repo>#N]` or `[BLOCKED arrrrny/<repo>#N]` if an issue was filed, and ends with `ALL CHECKS PASSED` (exit 0). Any unexpected assertion failure exits non-zero.
- **Offline determinism strategy**:
  - Uses synthetic in-memory traineddata `Uint8List` bytes (no real `.traineddata` downloads or filesystem dependencies).
  - Channel calls are mocked via injected `ChannelInvoke` closures and `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(MethodChannel('tesseract_ocr'), ...)`.
  - Timeout race and cancellation tests use `ZfaContext` deadlines and delayed `Completer` futures without sleeping unnecessarily.

## 4. Exhaustive Requirements Matrix

| ID | Package / Barrel | Feature Area | Public Surface | Core Assertions | Status |
| -- | ---------------- | ------------ | -------------- | --------------- | ------ |
| REQ-01 | `zuraffa_tesseract` / `zuraffa_tesseract.dart` | Zorphy v3 domain archetypes, ops & companions | `TesseractModel`, `TesseractRequest`, `TesseractRequestOps`, `TesseractText`, `TesseractTextOps` (+ 12 companions) | Wire round-trip, `encode`/`decode`, `usesVision`, `isEmpty`, patches & mocks | PASS |
| REQ-02 | `zuraffa_tesseract` / `zuraffa_tesseract.dart` | Envelope, model store, lifecycle mixin, engine & failures | `TesseractEngine`, `tesseractAppFailure`, `TesseractModelLifecycle`, `TesseractModelStore`, `ChannelInvoke`, `AppFailureMapper`, `TesseractPlatformEnvelope` | Single-completion timeout race, cancelled context abort, unmodifiable stored bytes | PASS |
| REQ-03 | `zuraffa_tesseract` / `zuraffa_tesseract.dart` | `TesseractPort`, `UnwiredTesseractPort`, `TesseractService` & `TesseractModule` | `TesseractModule`, `TesseractPort`, `TesseractService`, `UnwiredTesseractPort` | `port_not_wired`, `already_loaded`, `not_loaded` guards, module start/stop | PASS |
| REQ-04 | `zuraffa_tesseract_platform_interface` / `zuraffa_tesseract_platform_interface.dart` | Platform contract & token verification | `TesseractPlatformPort`, `tesseractPlatformContractToken` | `verifyToken()` matches `tesseractPlatformContractToken` verbatim | PASS |
| REQ-05 | `zuraffa_tesseract_android` / `zuraffa_tesseract_android.dart` | Android Tesseract4Android adapter offline | `AndroidTesseractChannel`, `AndroidTesseractPort`, `androidTesseractMethodChannel`, `androidTesseractChannel` | Bare-string `extractText` unwrap, channel name `'tesseract_ocr'`, error mapping | WORKAROUND(#16) |
| REQ-06 | `zuraffa_tesseract_darwin` / `zuraffa_tesseract_darwin.dart` | Darwin (iOS + macOS) SwiftyTesseract adapter offline | `DarwinTesseractChannel`, `DarwinTesseractPort`, `darwinTesseractMethodChannel`, `darwinTesseractChannel` | Channel name `'tesseract_ocr'`, full model/recognize/unload/dispose flow | WORKAROUND(#16) |
| REQ-07 | `zuraffa_tesseract_linux`, `zuraffa_tesseract_web` | Linux & Web adapters offline | `LinuxTesseractChannel`, `LinuxTesseractPort`, `linuxTesseractMethodChannel`, `linuxTesseractChannel`, `webTesseractChannel`, `WebTesseractChannel`, `WebTesseractPort` | Fake channel invoke, `blob:`/`data:`/`http(s)` image URL handling on web, error normalization | WORKAROUND(#16) |

### REQ-01: Zorphy v3 Domain Archetypes, Ops Extensions & Companions

- **Package & Barrel(s)**: `zuraffa_tesseract` — `package:zuraffa_tesseract/zuraffa_tesseract.dart`
- **Target Example File(s)**: `packages/zuraffa_tesseract/example/lib/main.dart`, `packages/zuraffa_tesseract/example/test/example_verification_test.dart`
- **Public Surface Covered**: `TesseractModel`, `TesseractRequest`, `TesseractRequestOps`, `TesseractText`, `TesseractTextOps` (plus 12 Zorphy companions rolled up under `TesseractModel`, `TesseractRequest`, `TesseractText`)
- **Scenario to Implement**: Construct `TesseractModel`, `TesseractRequest` (with image path/URL, multi-language `'eng+tur'`, raw Tesseract variables, and optional tessdata override), and `TesseractText`; exercise `TesseractRequestOps.encode` / `usesVision`, `TesseractTextOps.decode` / `isEmpty`, wire round-trips, `copyWith`, generated `Patch`, `MockData`, and `Lenses`/`Fields`.
- **Assertions Required**:
  - All 3 Zorphy archetypes satisfy equality after wire round-trip.
  - `TesseractRequestOps.encode` preserves language codes, variables, and optional tessdata override.
  - `TesseractTextOps.isEmpty` distinguishes whitespace/empty text from recognized content; `decode` handles both map and string payloads cleanly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Mutating the map passed as Tesseract variables after constructing `TesseractRequest` must not corrupt encoded output.
  - Verify `TesseractRequestOps.usesVision` handles both Vision and Tesseract configs cleanly.

### REQ-02: Shared Envelope, Model Store, Lifecycle Mixin, Engine & Failure Mapping

- **Package & Barrel(s)**: `zuraffa_tesseract` — `package:zuraffa_tesseract/zuraffa_tesseract.dart`
- **Target Example File(s)**: `packages/zuraffa_tesseract/example/test/example_verification_test.dart`
- **Public Surface Covered**: `TesseractEngine`, `tesseractAppFailure`, `TesseractModelLifecycle`, `TesseractModelStore`, `ChannelInvoke`, `AppFailureMapper`, `TesseractPlatformEnvelope`
- **Scenario to Implement**: Exercise `TesseractModelStore` (verify stored `Uint8List` is a defensive unmodifiable copy — mutating caller buffer does not alter stored bytes), `TesseractModelLifecycle`, `TesseractEngine`, `tesseractAppFailure` across native codes, and `TesseractPlatformEnvelope` with injected `ChannelInvoke` and custom `AppFailureMapper` covering: normal response, native error code, pre-cancelled `ZfaContext`, and timeout race where the channel responds after the deadline.
- **Assertions Required**:
  - Caller mutating the original `Uint8List` after `loadModel` does NOT mutate bytes held in `TesseractModelStore`.
  - Timeout race completes **exactly once** with retryable `TimeoutFailure`; late response is discarded cleanly.
  - `tesseractAppFailure` preserves native `AppFailure.code` on every mapped and unknown code.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Late-completing future throwing after timeout must not cause an unhandled async exception.
  - `TesseractModelStore` release on `unloadModel` and `dispose` must reclaim references cleanly.

### REQ-03: `TesseractPort`, `UnwiredTesseractPort`, `TesseractService` & `TesseractModule`

- **Package & Barrel(s)**: `zuraffa_tesseract` — `package:zuraffa_tesseract/zuraffa_tesseract.dart`
- **Target Example File(s)**: `packages/zuraffa_tesseract/example/lib/main.dart`, `packages/zuraffa_tesseract/example/test/example_verification_test.dart`
- **Public Surface Covered**: `TesseractModule`, `TesseractPort`, `TesseractService`, `UnwiredTesseractPort`
- **Scenario to Implement**: Start `TesseractModule` with no port (`UnwiredTesseractPort`) and assert every call returns typed `port_not_wired` failure. Restart with a fake `TesseractPort` and drive `isSupported` → `recognize` before load (`not_loaded`) → `loadModel` → duplicate `loadModel` (`already_loaded`) → `recognize` → `unloadModel` → `recognize` (`not_loaded`) → idempotent `stop()`.
- **Assertions Required**:
  - `UnwiredTesseractPort` returns `Err` with code `'port_not_wired'` on every method.
  - Double `loadModel` fails with `'already_loaded'` before touching `TesseractPort`.
  - `recognize` before `loadModel` (or after `unloadModel`) fails with `'not_loaded'` before touching `TesseractPort`.
  - `TesseractModule.stop()` disposes the injected port idempotently.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Calling `module.service` before `start()` or after `stop()` must remain safe/predictable (null per documented contract).

### REQ-04: Platform Interface Contract & Token Verification

- **Package & Barrel(s)**: `zuraffa_tesseract_platform_interface` — `package:zuraffa_tesseract_platform_interface/zuraffa_tesseract_platform_interface.dart`
- **Target Example File(s)**: `packages/zuraffa_tesseract_platform_interface/example/bin/zuraffa_tesseract_platform_interface_example.dart`
- **Public Surface Covered**: `TesseractPlatformPort`, `tesseractPlatformContractToken`
- **Scenario to Implement**: Implement a minimal pure-Dart `TesseractPlatformPort` subclass returning `tesseractPlatformContractToken` from `verifyToken()`, assert token equality, and verify a mismatched token is detectable.
- **Assertions Required**:
  - `verifyToken()` matches `tesseractPlatformContractToken`.
  - Compiles and runs in pure Dart with zero `package:flutter` imports.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Note `zuraffa_tesseract_platform_interface/pubspec.yaml` declares `plugin: true` even though it has no native sources — verify pub.dev dry-run cleanliness.

### REQ-05: Android Tesseract4Android Adapter Offline Verification

- **Package & Barrel(s)**: `zuraffa_tesseract_android` — `package:zuraffa_tesseract_android/zuraffa_tesseract_android.dart`
- **Target Example File(s)**: `packages/zuraffa_tesseract_android/example/test/example_verification_test.dart`
- **Public Surface Covered**: `AndroidTesseractChannel`, `AndroidTesseractPort`, `androidTesseractMethodChannel`, `androidTesseractChannel`
- **Scenario to Implement**: Verify `androidTesseractMethodChannel.name == 'tesseract_ocr'`; mock `'tesseract_ocr'` via `TestDefaultBinaryMessengerBinding` and test `androidTesseractChannel()` plus a direct `AndroidTesseractChannel` injected into `AndroidTesseractPort`. Specifically test the Android plugin's bare-string `extractText` response unwrapping, map error envelopes, cancelled `ZfaContext`, `loadModel`, `recognize`, `unloadModel`, and `dispose`.
- **Assertions Required**:
  - Bare-string `extractText` response from the Android Java plugin unwraps cleanly into `TesseractText`.
  - `AndroidTesseractPort.verifyToken()` equals `tesseractPlatformContractToken`.
  - Cancelled `ZfaContext` short-circuits `isSupported` / `recognize` with `abortFailure` before channel invoke.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Unexpected null/integer return from `extractText` must map to a typed `AppFailure`, not a cast exception.
  - Note `zuraffa_tesseract` version line (`8.0.0-dev.58`) lags the rest of the fleet (`8.0.0-dev.66`).

### REQ-06: Darwin (iOS + macOS) SwiftyTesseract Adapter Offline Verification

- **Package & Barrel(s)**: `zuraffa_tesseract_darwin` — `package:zuraffa_tesseract_darwin/zuraffa_tesseract_darwin.dart`
- **Target Example File(s)**: `packages/zuraffa_tesseract_darwin/example/test/example_verification_test.dart`
- **Public Surface Covered**: `DarwinTesseractChannel`, `DarwinTesseractPort`, `darwinTesseractMethodChannel`, `darwinTesseractChannel`
- **Scenario to Implement**: Verify `darwinTesseractMethodChannel.name == 'tesseract_ocr'`; mock it via `TestDefaultBinaryMessengerBinding` and test `darwinTesseractChannel()` + `DarwinTesseractPort` across `verifyToken()`, `isSupported`, `loadModel`, `recognize`, `unloadModel`, `dispose`, and native error mapping.
- **Assertions Required**:
  - `DarwinTesseractPort` completes full model lifecycle over the mocked `'tesseract_ocr'` channel.
  - Native errors normalize to typed `AppFailure` preserving original code.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Double `dispose()` on `DarwinTesseractPort` must be idempotent and release cached traineddata cleanly.

### REQ-07: Linux & Web Adapters Offline Verification

- **Package & Barrel(s)**: `zuraffa_tesseract_linux` — `package:zuraffa_tesseract_linux/zuraffa_tesseract_linux.dart`; `zuraffa_tesseract_web` — `package:zuraffa_tesseract_web/zuraffa_tesseract_web.dart`
- **Target Example File(s)**: `packages/zuraffa_tesseract_linux/example/test/example_verification_test.dart`, `packages/zuraffa_tesseract_web/example/test/example_verification_test.dart`
- **Public Surface Covered**: `LinuxTesseractChannel`, `LinuxTesseractPort`, `linuxTesseractMethodChannel`, `linuxTesseractChannel`, `webTesseractChannel`, `WebTesseractChannel`, `WebTesseractPort`
- **Scenario to Implement**: Exercise `LinuxTesseractPort` (via mocked `linuxTesseractMethodChannel` `'tesseract_ocr'` and `linuxTesseractChannel()`) and `WebTesseractPort` (via injected `WebTesseractChannel` / `webTesseractChannel()`) with `blob:`, `data:`, and `https:` image references, verifying `verifyToken()`, full lifecycle, error mapping, and idempotent `dispose()`.
- **Assertions Required**:
  - Both `LinuxTesseractPort` and `WebTesseractPort` pass `verifyToken() == tesseractPlatformContractToken` and return typed `Result<T, AppFailure>` for all operations.
  - Web adapter accepts `blob:`/`data:`/`https:` image references without filesystem assumptions.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Note `zuraffa_tesseract_web` exports no `*MethodChannel` constant (unlike `_android`, `_darwin`, `_linux`) — verify `webTesseractChannel` works offline under `flutter test` VM as well as web.

## 5. Public API Coverage Accounting

| Package | Barrel | Total Symbols | Primary Symbols | Zorphy Companions (Parents) | Covered by REQs | Unaccounted |
| ------- | ------ | ------------- | --------------- | --------------------------- | --------------- | ----------- |
| `zuraffa_tesseract` | `zuraffa_tesseract.dart` | `28` | `16` | `12` (`3`: `TesseractModel`, `TesseractRequest`, `TesseractText`) | `REQ-01..REQ-03` | `0` |
| `zuraffa_tesseract_platform_interface` | `zuraffa_tesseract_platform_interface.dart` | `2` | `2` | `0` (`0`) | `REQ-04` | `0` |
| `zuraffa_tesseract_android` | `zuraffa_tesseract_android.dart` | `4` | `4` | `0` (`0`) | `REQ-05` | `0` |
| `zuraffa_tesseract_darwin` | `zuraffa_tesseract_darwin.dart` | `4` | `4` | `0` (`0`) | `REQ-06` | `0` |
| `zuraffa_tesseract_linux` | `zuraffa_tesseract_linux.dart` | `4` | `4` | `0` (`0`) | `REQ-07` | `0` |
| `zuraffa_tesseract_web` | `zuraffa_tesseract_web.dart` | `3` | `3` | `0` (`0`) | `REQ-07` | `0` |

## 6. Gap & Workaround Log

Appended in real time by `package-example-build` whenever a real package or ecosystem misfire is discovered and filed via `/oracle-create-issue`.

| Req ID | Owning Repo | Misfire Summary | Issue (`/oracle-create-issue`) | Workaround / Status |
| ------ | ----------- | --------------- | ------------------------------ | ------------------- |
| REQ-05, REQ-06, REQ-07 | `arrrrny/zuraffa_tesseract` | `zuraffa_tesseract/pubspec.yaml` endorses `_android`, `_darwin`, `_linux`, and `_web` via `default_package`, but none declare `flutter.plugin`, emitting four plugin-resolution diagnostics on every `flutter test` run. | https://github.com/arrrrny/zuraffa_tesseract/issues/16 | `.workarounds/federated-plugin-endorsements/workaround.md` — examples wire sibling ports directly over fake channels; all assertions pass offline. |
