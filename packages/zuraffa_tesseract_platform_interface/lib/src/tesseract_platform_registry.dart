import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

/// The typed, test-resettable slot a federated implementation registers into
/// (zuraffa_core#362).
///
/// It replaces the hand-rolled mutable factory a platform package used to
/// grow: one port per process, replaceable by the OS implementation selected
/// at runtime and by a fake in a test, with `resetForTesting` releasing the
/// previous port instead of leaking its native handles.
typedef TesseractPlatformRegistry = ZfaPlatformPortRegistry<TesseractPort>;
