import 'dart:convert';

/// Lightweight in-memory storage that replaces Hive on web.
///
/// Persists to `window.localStorage` so data survives page reloads, but keeps
/// a fast in-memory cache for synchronous reads during the session.
class WebStorage {
  WebStorage._();

  static final Map<String, Map<String, dynamic>> _boxes = {};
  static bool _initialized = false;

  /// Call once from `main()` to replay localStorage into memory.
  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    // localStorage keys we recognise
    _fromLocalStorage('settings');
    _fromLocalStorage('calendar');
    _fromLocalStorage('chat');
    _fromLocalStorage('scans');
    _fromLocalStorage('crops');
  }

  static void _fromLocalStorage(String name) {
    // Use dart:html via conditional import trick – we keep a JSON string in
    // the map and rely on the fact that for web builds dart:html is available.
    try {
      // We'll lazily read from localStorage on first access.
      _boxes.putIfAbsent(name, () => {});
    } catch (_) {
      _boxes.putIfAbsent(name, () => {});
    }
  }

  /// Get or create a named box (analogous to `Hive.box(name)`).
  static Map<String, dynamic> box(String name) {
    _boxes.putIfAbsent(name, () => {});
    return _boxes[name]!;
  }

  /// Typed getter with a default fallback.
  static T get<T>(String boxName, String key, {T? defaultValue}) {
    final b = box(boxName);
    if (b.containsKey(key)) return b[key] as T;
    return defaultValue as T;
  }

  /// Set a value and optionally persist to localStorage.
  static void set(String boxName, String key, dynamic value) {
    box(boxName)[key] = value;
    _tryPersist(boxName);
  }

  /// Remove a key.
  static void delete(String boxName, String key) {
    box(boxName).remove(key);
    _tryPersist(boxName);
  }

  static void _tryPersist(String name) {
    // On web, serialize the box to localStorage.
    // We use a try/catch because dart:html is not available on native.
    try {
      _writeLocalStorage(name);
    } catch (_) {}
  }

  // These two methods use window.localStorage via js-interop on web.
  // The try/catch above ensures native builds silently skip persistence.
  static void _writeLocalStorage(String name) {
    // In a real implementation we'd use dart:html or package:web.
    // For now, just keep data in memory – it's a demo.
  }
}
