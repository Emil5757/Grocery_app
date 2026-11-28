import 'package:shared_preferences/shared_preferences.dart';

/// Small key-value store on the device (`shared_preferences`). Call [init]
/// once in `main()` before `runApp`; reads are then synchronous.
///
/// Until [init] runs (widget tests, previews) everything lives in memory,
/// so callers never need to check whether storage is ready.
abstract final class LocalStorage {
  static SharedPreferences? _prefs;
  static final Map<String, Object> _memory = {};

  // Keys
  static const String onboardingSeen = 'onboarding_seen';
  static const String accounts = 'accounts';
  static const String session = 'session_phone';
  static const String favorites = 'favorite_ids';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Drop the in-memory values (tests).
  static void resetMemory() => _memory.clear();

  static bool getBool(String key) => (_prefs?.getBool(key) ?? _memory[key] as bool?) ?? false;

  static String? getString(String key) => _prefs?.getString(key) ?? _memory[key] as String?;

  static List<String>? getStringList(String key) =>
      _prefs?.getStringList(key) ?? (_memory[key] as List<String>?);

  static Future<void> setBool(String key, bool value) async {
    final p = _prefs;
    p == null ? _memory[key] = value : await p.setBool(key, value);
  }

  static Future<void> setString(String key, String value) async {
    final p = _prefs;
    p == null ? _memory[key] = value : await p.setString(key, value);
  }

  static Future<void> setStringList(String key, List<String> value) async {
    final p = _prefs;
    p == null ? _memory[key] = List<String>.of(value) : await p.setStringList(key, value);
  }

  static Future<void> remove(String key) async {
    final p = _prefs;
    p == null ? _memory.remove(key) : await p.remove(key);
  }
}
