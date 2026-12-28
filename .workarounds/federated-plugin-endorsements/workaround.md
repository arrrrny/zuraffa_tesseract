# Workaround: federated-plugin-endorsements

## Issue

- https://github.com/arrrrny/zuraffa_tesseract/issues/16

## Why

`packages/zuraffa_tesseract/pubspec.yaml` declares `flutter.plugin.platforms.*.default_package`
endorsements for `zuraffa_tesseract_android`, `zuraffa_tesseract_darwin` (iOS + macOS),
`zuraffa_tesseract_linux`, and `zuraffa_tesseract_web`, but none of those four sibling
packages declare a `flutter.plugin` section (`implements: zuraffa_tesseract` and
`platforms: ...`).

As a result, running `flutter test` in `packages/zuraffa_tesseract/example` emits four
Flutter plugin-resolution diagnostics:

```text
Package zuraffa_tesseract:android references zuraffa_tesseract_android:android
as the default plugin, but the package does not exist, or is not a plugin
package.
...
```

(Same for `ios`, `linux`, and `macos`; `web` also omits `flutter.plugin.platforms.web`.)

## What Changed (Example Only)

- No `lib/` or package `pubspec.yaml` files were modified.
- `packages/zuraffa_tesseract/example/test/example_verification_test.dart` explicitly
  imports and instantiates all four sibling adapters over injected fake channels and
  mocked `MethodChannel('tesseract_ocr')` handlers rather than relying on Flutter's
  endorsed plugin auto-registration.
- Inline comment: `WORKAROUND(federated-plugin-endorsements): https://github.com/arrrrny/zuraffa_tesseract/issues/16 — .workarounds/federated-plugin-endorsements/workaround.md`.

## Proper Implementation Plan

In `arrrrny/zuraffa_tesseract`:
1. Either add `flutter.plugin.implements: zuraffa_tesseract` + `platforms:` declarations
   to `zuraffa_tesseract_android`, `zuraffa_tesseract_darwin`, `zuraffa_tesseract_linux`,
   and `zuraffa_tesseract_web`, OR remove the `default_package` endorsements from
   `packages/zuraffa_tesseract/pubspec.yaml` if they remain opt-in non-plugin wrappers.
2. Align `test/federated_blueprint_test.dart` with the chosen contract.

## Exit Criteria

- `flutter test --concurrency=2 test/example_verification_test.dart` in
  `packages/zuraffa_tesseract/example` runs with zero `references ... as the default plugin`
  diagnostics across all endorsed platforms.
- Remove this workaround directory and the inline `WORKAROUND` marker.
