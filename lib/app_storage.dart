import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_data.dart';

class AppStorage {
  static const String _profileKey = 'daheeh_profile_v2';
  static const String _subjectsKey = 'daheeh_subjects_v2';
  static const String _scheduleKey = 'daheeh_schedule_v2';
  static const String _deadlinesKey = 'daheeh_deadlines_v2';
  static const String _libraryKey = 'daheeh_library_v2';
  static const String _flashcardsKey = 'daheeh_flashcards_v2';
  static const String _gpaKey = 'daheeh_gpa_v2';
  static const String _expensesKey = 'daheeh_expenses_v2';
  static const String _tasbeehKey = 'daheeh_tasbeeh_v2';
  static const String _aiKeyKey = 'daheeh_ai_key_v2';

  static Future<void> saveProfile(StudentProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  static Future<StudentProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return StudentProfile.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveSubjects(List<SubjectModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_subjectsKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<SubjectModel>> loadSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_subjectsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => SubjectModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveSchedule(List<ScheduleItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_scheduleKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<ScheduleItem>> loadSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scheduleKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => ScheduleItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveDeadlines(List<DeadlineItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deadlinesKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<DeadlineItem>> loadDeadlines() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_deadlinesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => DeadlineItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveLibrary(List<LibraryFileItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_libraryKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<LibraryFileItem>> loadLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_libraryKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => LibraryFileItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveFlashcards(List<FlashcardItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_flashcardsKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<FlashcardItem>> loadFlashcards() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_flashcardsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => FlashcardItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveGpaCourses(List<GpaCourse> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_gpaKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<GpaCourse>> loadGpaCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_gpaKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => GpaCourse.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveExpenses(List<ExpenseItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_expensesKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  static Future<List<ExpenseItem>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_expensesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => ExpenseItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveTasbeeh(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_tasbeehKey, count);
  }

  static Future<int> loadTasbeeh() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_tasbeehKey) ?? 0;
  }

  static Future<void> saveAiApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_aiKeyKey, key.trim());
  }

  static Future<String> loadAiApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_aiKeyKey) ?? '';
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}