# zuraffa_tesseract

Tesseract OCR for the Zuraffa ecosystem — a federated plugin covering
Android, iOS, macOS, Web, and Linux.

The package is an **abstraction**: a pure-Dart port (`TesseractPort`), a facade
(`TesseractService`) that owns the loaded-model registry, typed failures, and
the `TesseractModule` composition unit. The actual OCR work happens in platform adapters, each of
which implements the port over an injected channel.

The native side is the [`tesseract_ocr`](https://pub.dev/packages/tesseract_ocr)
plugin (Android/Tesseract4Android, Darwin/SwiftyTesseract, Linux/C++,
Web/tesseract.js): every adapter depends on it and talks to its
`MethodChannel('tesseract_ocr')`. The adapters carry no native sources of their
own, so their pubspecs no longer declare plugin classes nothing implements.

## Packages

| Package | Role | Status |
|---|---|---|
| `zuraffa_tesseract` | Pure-Dart port, facade, typed failures, `TesseractModule`; owns the channel envelope, traineddata store and model-lifecycle mixin | ✅ |
| `zuraffa_tesseract_platform_interface` | Kernel-facing contract: `TesseractPlatformPort` (a `ZfaPlatformPort` with `verifyToken()`); depends on `zuraffa_core` only | ✅ |
| `zuraffa_tesseract_darwin` | iOS + macOS adapter (SwiftyTesseract 4.0.1+ via SPM) | ✅ |
| `zuraffa_tesseract_android` | Android adapter (Tesseract4Android) | ✅ |
| `zuraffa_tesseract_web` | Web adapter (tesseract.js WebAssembly) | ✅ |
| `zuraffa_tesseract_linux` | Linux adapter (system tesseract via C++ interop) | ✅ |

## Contract

```dart
abstract class TesseractPort {
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context);
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  });
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  });
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  });
  Future<void> dispose();
}
```

Every method takes the ambient `ZfaContext` and answers a typed `Result`:
a raw exception never crosses the boundary. The port implements
`TesseractPlatformPort` from `zuraffa_tesseract_platform_interface` (a
`ZfaPlatformPort` whose `verifyToken()` names the contract it was built
against), and `TesseractModule.stop()` disposes it, which releases native
handles and the persisted traineddata.

`TesseractRequest` (the OCR config) and `TesseractText` (the OCR result) are
`@ZorphyValue()` archetypes: their data, wire codecs and descriptors are
generated into `*.zorphy.dart`, and behavior Zorphy does not generate
(`encode`, `usesVision`, `isEmpty`, `decode`) lives in the
`TesseractRequestOps` / `TesseractTextOps` extensions. Regenerate with
`dart run build_runner build`; never edit a `.zorphy.dart` by hand.

`TesseractRequest` carries the image reference (a path, or a
`blob:`/`data:`/`http(s)` URL on web), the language codes (`eng`, `eng+tur`),
the raw Tesseract variables, and an optional tessdata override.

`TesseractService` adds the lifecycle rules the platform cannot be trusted to
enforce: a double `loadModel` is `already_loaded`, a `recognize` before its
load is `not_loaded`, and both fail before the channel is touched.

`TesseractModule implements ZfaModule` is the composition unit: it owns the
service lifecycle (`start` builds it, `stop` releases it idempotently) and
takes its capability port by constructor injection.

## Usage

```dart
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';
import 'package:zuraffa_tesseract_darwin/zuraffa_tesseract_darwin.dart';

// Wire the adapter for the running platform once, at composition time
// (…_android / …_web / …_linux are the other three).
final module = TesseractModule(
  port: DarwinTesseractPort(channel: darwinTesseractChannel()),
);

final context = ZfaContext.root();
await module.start(context);

final ocr = module.service!;
await ocr.loadModel(id: 'eng', bytes: engTrainedData, context: context);
final text = await ocr.recognize(
  modelId: 'eng',
  request: const TesseractRequest(image: '/tmp/shot.png', language: 'eng'),
  context: context,
);
```

Without an injected port every call answers a typed `port_not_wired`
failure rather than a null dereference.

## Design notes

- **One completion, exactly once.** Recognition is a timeout race: the engine
  can finish as the deadline fires. `TesseractPlatformEnvelope` serialises the
  result so the channel answers once, and turns the overrun into a retryable
  `TimeoutFailure`.
- **The context is enforced at the boundary.** Every envelope call runs through
  `ZfaPlatformCallGuard`: a cancelled or expired `ZfaContext` never reaches the
  platform, the await is bounded by its deadline, and a result that arrived
  after a cancel is discarded in favour of the abort failure.
- **The boundary speaks the kernel's vocabulary.** Native codes normalize to
  `AppFailure` variants (`TimeoutFailure`, `NotFoundFailure`,
  `PolicyDeniedFailure`, `NetworkFailure`, …), with the original code kept in
  `AppFailure.code` so the adapter taxonomy stays observable.
- **Heavy pure work runs off the main isolate.** Each adapter takes a
  `ZfaComputePool` (default `InlineComputePool`): request encoding and OCR
  payload decoding are submitted to it with the caller's context, while the
  channel call itself stays on the platform thread.
- **Traineddata is persisted, not dropped.** `loadModel` keeps a defensive,
  unmodifiable copy of the bytes in a `TesseractModelStore`; `unloadModel` and
  `dispose` release it.
- **Fix at the package layer.** A defect in an adapter is fixed in that
  adapter, not patched around in a consumer app.

## Testing

```sh
flutter pub get                   # the workspace resolves all six packages
dart test -j 2 packages/zuraffa_tesseract/test packages/zuraffa_tesseract_platform_interface/test
flutter test --concurrency=2 packages/<adapter>/test   # android, darwin, linux, web
```

Concurrency is capped at 2 — this repo is developed on the shared pool host.

The repo gates are `dart format --set-exit-if-changed .`,
`dart analyze --fatal-infos`, the `api.txt` goldens
(`dart run api_summary -p packages/<name> -c`), `zfa proof check` at the
workspace root and in every member, `zci manifest-check --profile
federated-plugin`, and `./scripts/local_ci.sh` (the local replay of the launch
CI in `.github/workflows/ci.yml`, a SHA-pinned caller of
`arrrrny/zuraffa_ci`'s reusable federated-plugin workflow; the mutation gate is
`.github/workflows/mutation.yml`).

## License

BSD 3-Clause. See [LICENSE](../LICENSE).