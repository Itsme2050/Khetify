import 'dart:convert';
import 'dart:js_interop';

/// In-memory storage implementation used on web.
///
/// Persists data to `window.localStorage` so it survives page reloads.
class Storage {
  Storage._();

  static final Map<String, Map<String, dynamic>> _boxes = {};

  /// Load previously persisted data from localStorage into memory.
  static Future<void> init({List<String> boxNames = const []}) async {
    for (final name in boxNames) {
      final stored = _readFromLocalStorage(name);
      _boxes[name] = stored != null
          ? (_tryDecodeMap(stored) ?? {})
          : {};
    }
  }

  /// Read a value from a named box.
  static T? get<T>(String boxName, String key, {T? defaultValue}) {
    final box = _boxes.putIfAbsent(boxName, () => {});
    if (box.containsKey(key)) return box[key] as T?;
    return defaultValue;
  }

  /// Write a value and persist to localStorage.
  static void set<T>(String boxName, String key, T value) {
    final box = _boxes.putIfAbsent(boxName, () => {});
    box[key] = value;
    _writeToLocalStorage(boxName);
  }

  /// Delete a key and persist.
  static void delete(String boxName, String key) {
    final box = _boxes.putIfAbsent(boxName, () => {});
    box.remove(key);
    _writeToLocalStorage(boxName);
  }

  // ---------------------------------------------------------------------------
  // localStorage helpers (use package:web / dart:js_interop)
  // ---------------------------------------------------------------------------

  static String? _readFromLocalStorage(String key) {
    try {
      return _localStorageGetItem(key);
    } catch (_) {
      return null;
    }
  }

  static void _writeToLocalStorage(String key) {
    try {
      final data = _boxes[key];
      if (data != null) {
        _localStorageSetItem(key, jsonEncode(data));
      }
    } catch (_) {}
  }

  // dart:js_interop bindings for window.localStorage – these compile to JS
  // and are tree-shaken on native.
  @JS('localStorage.getItem')
  external static String? _localStorageGetItem(String key);

  @JS('localStorage.setItem')
  external static void _localStorageSetItem(String key, String value);

  static Map<String, dynamic>? _tryDecodeMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }
}
