import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'universities_data.dart';
import 'subjects_schedule_screen.dart';
import 'smart_tracking_screen.dart';

class StorageService {
  static const String _keyIsSetupDone = 'is_setup_done';
  static const String _keyUserData = 'user_data';

  static Future<void> saveFullProfile({
    required String studentName,
    required UniversityModel university,
    required String faculty,
    required String major,
    required List<SubjectItem> subjects,
    required List<LectureSlot> schedule,
    required String budgetPeriod,
    required double totalBudget,
    required double fixedExpenses,
    required double remainingBudget,
    required double dailyAllowance,
    required double dailyStudyGoalHours,
    required String studyStyle,
    required double dailyCommuteHours,
    required List<TaskDeadlineItem> deadlines,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'studentName': studentName,
      'universityName': university.name,
      'faculty': faculty,
      'major': major,
      'subjects': subjects.map((s) => {'name': s.name, 'difficulty': s.difficulty, 'color': s.color.value}).toList(),
      'schedule': schedule.map((l) => {'day': l.day, 'subjectName': l.subjectName, 'type': l.type, 'startTime': l.startTime, 'endTime': l.endTime}).toList(),
      'budgetPeriod': budgetPeriod,
      'totalBudget': totalBudget,
      'fixedExpenses': fixedExpenses,
      'remainingBudget': remainingBudget,
      'dailyAllowance': dailyAllowance,
      'dailyStudyGoalHours': dailyStudyGoalHours,
      'studyStyle': studyStyle,
      'dailyCommuteHours': dailyCommuteHours,
      'deadlines': deadlines.map((d) => {'title': d.title, 'subjectName': d.subjectName, 'type': d.type, 'deadline': d.deadline.toIso8601String()}).toList(),
    };
    await prefs.setString(_keyUserData, jsonEncode(data));
    await prefs.setBool(_keyIsSetupDone, true);
  }

  static Future?> loadFullProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyIsSetupDone) != true) return null;
    final raw = prefs.getString(_keyUserData);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}