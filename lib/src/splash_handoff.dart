// Conditional export: use the web implementation when running on the web,
// otherwise use a stub.
export 'splash_handoff_stub.dart'
    if (dart.library.html) 'splash_handoff_web.dart';
