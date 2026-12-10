import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _profileKey = 'daheeh_user_profile';
  static const String _tasksKey = 'daheeh_tasks';
  static const String _scheduleKey = 'daheeh_schedule';
  static const String _libraryKey = 'daheeh_library';
  static const String _budgetKey = 'daheeh_budget';

  static Future saveFullProfile({
    dynamic studentName,
    dynamic university,
    dynamic faculty,
    dynamic major,
    dynamic subjects,
    dynamic schedule,
    dynamic budgetPeriod,
    dynamic totalBudget,
    dynamic fixedExpenses,
    dynamic remainingBudget,
    dynamic dailyAllowance,
    dynamic dailyStudyGoalHours,
    dynamic studyStyle,
    dynamic dailyCommuteHours,
    dynamic deadlines,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'studentName': studentName,
      'university': university?.toString(),
      'faculty': faculty,
      'major': major,
      'budgetPeriod': budgetPeriod,
      'totalBudget': totalBudget,
      'fixedExpenses': fixedExpenses,
      'remainingBudget': remainingBudget,
      'dailyAllowance': dailyAllowance,
      'dailyStudyGoalHours': dailyStudyGoalHours,
      'studyStyle': studyStyle,
      'dailyCommuteHours': dailyCommuteHours,
    };
    await prefs.setString(_profileKey, jsonEncode(data));
  }

  static Future loadFullProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_profileKey);
    if (data == null || data.isEmpty) return null;
    try {
      return jsonDecode(data);
    } catch (_) {
      return null;
    }
  }

  static Future saveList(String key, List items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
  }

  static Future<List> loadList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);
    if (data == null || data.isEmpty) return [];
    try {
      return jsonDecode(data) as List;
    } catch (_) {
      return [];
    }
  }

  static Future saveTasks(List tasks) => saveList(_tasksKey, tasks);
  static Future<List> loadTasks() => loadList(_tasksKey);

  static Future saveSchedule(List schedule) => saveList(_scheduleKey, schedule);
  static Future<List> loadSchedule() => loadList(_scheduleKey);

  static Future saveLibrary(List files) => saveList(_libraryKey, files);
  static Future<List> loadLibrary() => loadList(_libraryKey);

  static Future saveBudget(List expenses) => saveList(_budgetKey, expenses);
  static Future<List> loadBudget() => loadList(_budgetKey);
}