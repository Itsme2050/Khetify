import 'package:hive_flutter/hive_flutter.dart';

/// Hive-backed storage implementation used on native (Android / iOS / desktop)
/// platforms.
class Storage {
  Storage._();

  /// Open the given Hive boxes.  Call once from `main()`.
  static Future<void> init({List<String> boxNames = const []}) async {
    // Only call Hive.initFlutter once.
    try {
      await Hive.initFlutter();
    } catch (_) {}
    for (final name in boxNames) {
      try {
        await Hive.openBox(name);
      } catch (_) {}
    }
  }

  /// Read a value from a Hive box.
  static T? get<T>(String boxName, String key, {T? defaultValue}) {
    try {
      final result = Hive.box(boxName).get(key, defaultValue: defaultValue);
      return result as T?;
    } catch (_) {
      return defaultValue;
    }
  }

  /// Write a value to a Hive box.
  static void set<T>(String boxName, String key, T value) {
    try {
      Hive.box(boxName).put(key, value);
    } catch (_) {}
  }

  /// Delete a key from a Hive box.
  static void delete(String boxName, String key) {
    try {
      Hive.box(boxName).delete(key);
    } catch (_) {}
  }
}
