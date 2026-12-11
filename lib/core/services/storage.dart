// -----------------------------------------------------------------------------
// Platform-conditional storage export.
//
//   dart.library.io   → lib/core/services/src/storage_hive.dart
//   dart.library.html → lib/core/services/src/storage_web.dart
//   fallback          → lib/core/services/src/storage_stub.dart
// -----------------------------------------------------------------------------
export 'src/storage_stub.dart'
    if (dart.library.io) 'src/storage_hive.dart'
    if (dart.library.html) 'src/storage_web.dart';
