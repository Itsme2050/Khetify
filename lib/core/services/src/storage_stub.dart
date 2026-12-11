/// Fallback storage implementation — used when neither `dart:io` nor
/// `dart:html` is available (shouldn't happen in practice).
class Storage {
  Storage._();

  static Future<void> init({List<String> boxNames = const []}) async {}

  static T? get<T>(String boxName, String key, {T? defaultValue}) => defaultValue;

  static void set<T>(String boxName, String key, T value) {}

  static void delete(String boxName, String key) {}
}
