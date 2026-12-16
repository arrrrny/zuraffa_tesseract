# zuraffa_tesseract_platform_interface

Shared adapter-helper library for the `zuraffa_tesseract` platform adapters:
the `ZfaContext`-guarded MethodChannel envelope (timeout race protection, error
taxonomy hook, single-completion guarantee), the traineddata model store, and
the model-lifecycle mixin.

## This is not the federated plugin interface

Despite the name, this package is deliberately a **shared helper library**, not
the standard federated `platform_interface` where OS implementations register a
port. The capability port (`TesseractPort`) and its value types
(`TesseractModel`, `TesseractRequest`, `TesseractText`, `TesseractEngine`,
`tesseractAppFailure`) live in `zuraffa_tesseract`, which owns the public
contract of the capability.

That makes the dependency direction app ← interface ← adapters by design: the
adapters depend on both packages, and there is no service locator anywhere in
the chain (each adapter takes its port's collaborators by constructor
injection). Moving the port into this package would invert the layout, but it
is a deliberate non-goal while `zuraffa_tesseract` is the single contract the
adapters and the consuming app share.
