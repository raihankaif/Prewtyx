import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stateless wrapper around SharedPreferences for local JSON persistence.
class LocalStorageService {
  static const String _sourcesKey = 'prewtyx_sources_v1';
  static const String _sourcesInitializedKey = 'prewtyx_sources_init_v1';
  static const String _settingsKey = 'prewtyx_settings_v1';
  static const String _lastSeenKey = 'prewtyx_last_seen_v1';

  Future<bool> hasInitializedSources() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sourcesInitializedKey) ?? false;
  }

  Future<List<Map<String, dynamic>>> loadSources() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sourcesKey);
    if (raw == null || raw.isEmpty) {
      return const <Map<String, dynamic>>[];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const <Map<String, dynamic>>[];
    }
    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> saveSources(List<Map<String, dynamic>> sources) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sourcesKey, jsonEncode(sources));
    await prefs.setBool(_sourcesInitializedKey, true);
  }

  Future<Map<String, dynamic>?> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return null;
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  Future<Map<String, dynamic>?> loadLastSeen() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastSeenKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return null;
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<void> saveLastSeen(Map<String, dynamic>? bookmark) async {
    final prefs = await SharedPreferences.getInstance();
    if (bookmark == null) {
      await prefs.remove(_lastSeenKey);
      return;
    }
    await prefs.setString(_lastSeenKey, jsonEncode(bookmark));
  }
}
