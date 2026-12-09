import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _profileKey = 'daheeh_user_profile';
  static const String _tasksKey = 'daheeh_tasks';
  static const String _scheduleKey = 'daheeh_schedule';
  static const String _libraryKey = 'daheeh_library';
  static const String _budgetKey = 'daheeh_budget';

  static Future<void> saveFullProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile));
  }

  static Future?> loadFullProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_profileKey);
    if (data == null || data.isEmpty) return null;
    try {
      return jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveList(String key, List> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
  }

  static Future<List>> loadList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);
    if (data == null || data.isEmpty) return [];
    try {
      final decoded = jsonDecode(data) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveTasks(List> tasks) => saveList(_tasksKey, tasks);
  static Future<List>> loadTasks() => loadList(_tasksKey);

  static Future<void> saveSchedule(List> schedule) => saveList(_scheduleKey, schedule);
  static Future<List>> loadSchedule() => loadList(_scheduleKey);

  static Future<void> saveLibrary(List> files) => saveList(_libraryKey, files);
  static Future<List>> loadLibrary() => loadList(_libraryKey);

  static Future<void> saveBudget(List> expenses) => saveList(_budgetKey, expenses);
  static Future<List>> loadBudget() => loadList(_budgetKey);
}