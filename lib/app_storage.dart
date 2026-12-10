import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_data.dart';

class AppStorage {
  static const String _kProfile = 'daheeh_profile_v2';
  static const String _kSubjects = 'daheeh_subjects_v2';
  static const String _kSchedule = 'daheeh_schedule_v2';
  static const String _kDeadlines = 'daheeh_deadlines_v2';
  static const String _kExpenses = 'daheeh_expenses_v2';
  static const String _kLibrary = 'daheeh_library_v2';
  static const String _kGpa = 'daheeh_gpa_v2';
  static const String _kFlashcards = 'daheeh_flashcards_v2';
  static const String _kTasbeeh = 'daheeh_tasbeeh_v2';
  static const String _kAiKey = 'daheeh_gemini_key_v2';

  static Future<void> saveProfile(StudentProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  static Future<StudentProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return StudentProfile.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveSubjects(List<SubjectModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_kSubjects, encoded);
  }

  static Future<List<SubjectModel>> loadSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSubjects);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => SubjectModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveSchedule(List<ScheduleItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_kSchedule, encoded);
  }

  static Future<List<ScheduleItem>> loadSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSchedule);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => ScheduleItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveDeadlines(List<DeadlineItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_kDeadlines, encoded);
  }

  static Future<List<DeadlineItem>> loadDeadlines() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kDeadlines);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => DeadlineItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveExpenses(List<ExpenseItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_kExpenses, encoded);
  }

  static Future<List<ExpenseItem>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kExpenses);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => ExpenseItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveLibrary(List<LibraryFileItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_kLibrary, encoded);
  }

  static Future<List<LibraryFileItem>> loadLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kLibrary);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map(
            (e) =>
                LibraryFileItem.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveGpaCourses(List<GpaCourse> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_kGpa, encoded);
  }

  static Future<List<GpaCourse>> loadGpaCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kGpa);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => GpaCourse.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveFlashcards(List<FlashcardItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_kFlashcards, encoded);
  }

  static Future<List<FlashcardItem>> loadFlashcards() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kFlashcards);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map(
            (e) => FlashcardItem.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveTasbeehCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTasbeeh, count);
  }

  static Future<int> loadTasbeehCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kTasbeeh) ?? 0;
  }

  static Future<void> saveAiApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAiKey, key);
  }

  static Future<String> loadAiApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kAiKey) ?? '';
  }
}