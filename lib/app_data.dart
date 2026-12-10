import 'package:flutter/material.dart';

class UniversityItem {
  final String name;
  final String code;
  final int colorValue;
  final bool isAzhar;

  const UniversityItem({
    required this.name,
    required this.code,
    required this.colorValue,
    this.isAzhar = false,
  });

  Color get color => Color(colorValue);
}

class AppData {
  static const List<UniversityItem> universities = [
    UniversityItem(name: 'جامعة الأزهر', code: 'AZU', colorValue: 0xFF0F766E, isAzhar: true),
    UniversityItem(name: 'جامعة القاهرة', code: 'CU', colorValue: 0xFF1D4ED8),
    UniversityItem(name: 'جامعة عين شمس', code: 'ASU', colorValue: 0xFF2563EB),
    UniversityItem(name: 'جامعة حلوان', code: 'HU', colorValue: 0xFF0284C7),
    UniversityItem(name: 'جامعة المنصورة', code: 'MANS', colorValue: 0xFF0369A1),
    UniversityItem(name: 'جامعة الزقازيق', code: 'ZU', colorValue: 0xFF7C3AED),
    UniversityItem(name: 'جامعة بنها', code: 'BU', colorValue: 0xFF0D9488),
    UniversityItem(name: 'جامعة الإسكندرية', code: 'ALEXU', colorValue: 0xFF1E40AF),
    UniversityItem(name: 'جامعة أسيوط', code: 'AUN', colorValue: 0xFFB45309),
    UniversityItem(name: 'جامعة قناة السويس', code: 'SCU', colorValue: 0xFF0E7490),
    UniversityItem(name: 'جامعة طنطا', code: 'TU', colorValue: 0xFF4338CA),
    UniversityItem(name: 'الجامعة الحديثة', code: 'MTI', colorValue: 0xFFDC2626),
    UniversityItem(name: 'الجامعة الأمريكية', code: 'AUC', colorValue: 0xFF1E3A8A),
    UniversityItem(name: 'الجامعة البريطانية', code: 'BUE', colorValue: 0xFF991B1B),
    UniversityItem(name: 'الجامعة الألمانية', code: 'GUC', colorValue: 0xFFD97706),
    UniversityItem(name: 'الجامعة الفرنسية', code: 'UFE', colorValue: 0xFF2563EB),
    UniversityItem(name: 'الجامعة الروسية', code: 'ERU', colorValue: 0xFFB91C1C),
    UniversityItem(name: 'الجامعة الصينية', code: 'ECU', colorValue: 0xFFEA580C),
    UniversityItem(name: 'الجامعة اليابانية', code: 'E-JUST', colorValue: 0xFFE11D48),
    UniversityItem(name: 'جامعة مصر للعلوم والتكنولوجيا', code: 'MUST', colorValue: 0xFF059669),
    UniversityItem(name: 'جامعة زويل', code: 'ZC', colorValue: 0xFF0284C7),
    UniversityItem(name: 'جامعة الجلالة', code: 'GU', colorValue: 0xFF4F46E5),
    UniversityItem(name: 'جامعة الملك سلمان', code: 'KSIU', colorValue: 0xFF15803D),
    UniversityItem(name: 'جامعة بدر', code: 'BUC', colorValue: 0xFF1D4ED8),
    UniversityItem(name: 'جامعة سيناء', code: 'SU', colorValue: 0xFFD97706),
    UniversityItem(name: 'جامعة 6 أكتوبر', code: 'O6U', colorValue: 0xFF7E22CE),
    UniversityItem(name: 'جامعة المستقبل', code: 'FUE', colorValue: 0xFF0891B2),
    UniversityItem(name: 'جامعة النيل', code: 'NU', colorValue: 0xFF2563EB),
    UniversityItem(name: 'جامعة مصر للمعلوماتية', code: 'EUI', colorValue: 0xFF6D28D9),
    UniversityItem(name: 'جامعة أكتوبر للعلوم الحديثة والآداب', code: 'MSA', colorValue: 0xFF16A34A),
    UniversityItem(name: 'جامعة أخرى', code: 'UNI', colorValue: 0xFF475569),
  ];

  static const List<String> azharOnlyFaculties = [
    'كلية أصول الدين',
    'كلية الشريعة والقانون',
    'كلية اللغة العربية',
    'كلية الدراسات الإسلامية والعربية',
    'كلية الدعوة الإسلامية',
    'كلية القرآن الكريم للقراءات وعلومها',
    'كلية اللغات والترجمة (الأزهر)',
    'كلية الدراسات الإنسانية',
  ];

  static const List<String> generalFaculties = [
    'كلية الطب البشري',
    'كلية طب الأسنان',
    'كلية الصيدلة',
    'كلية العلاج الطبيعي',
    'كلية الطب البيطري',
    'كلية التمريض',
    'كلية العلوم الصحية التطبيقية',
    'كلية الهندسة',
    'كلية الحاسبات والذكاء الاصطناعي',
    'كلية العلوم',
    'كلية الزراعة',
    'كلية التجارة وإدارة الأعمال',
    'كلية الاقتصاد والعلوم السياسية',
    'كلية الحقوق',
    'كلية الآداب',
    'كلية الألسن واللغات',
    'كلية الإعلام',
    'كلية التربية',
    'كلية التربية النوعية',
    'كلية التربية الرياضية',
    'كلية الفنون الجميلة',
    'كلية الفنون التطبيقية',
    'كلية السياحة والفنادق',
    'كلية الآثار',
    'كلية الخدمة الاجتماعية',
    'كلية الطفولة المبكرة',
    'كلية الاقتصاد المنزلي',
    'كلية أخرى',
  ];

  static List<String> getFacultiesFor(String universityName) {
    final uni = findUniversity(universityName);
    if (uni.isAzhar) {
      return [...azharOnlyFaculties, ...generalFaculties];
    }
    return generalFaculties;
  }

  static UniversityItem findUniversity(String name) {
    for (final u in universities) {
      if (u.name == name) return u;
    }
    return universities.last;
  }

  static const List<String> weekDays = [
    'السبت',
    'الأحد',
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  static const List<String> difficultyLevels = [
    'سهلة',
    'متوسطة',
    'صعبة',
    'نار 🔥',
  ];

  static const List<String> deadlineTypes = [
    'أسايمنت',
    'كويز',
    'ميدتيرم',
    'بروجكت',
    'فاينل',
    'مهمة',
  ];

  static const List<String> libraryCategories = [
    'محاضرات وسلايدات',
    'كتب ومراجع',
    'ملخصات',
    'امتحانات سابقة',
  ];
}

class StudentProfile {
  String name;
  String universityName;
  String faculty;
  String major;
  double commuteHours;
  double commuteCost;
  String budgetType; // 'شهري' أو 'أسبوعي'
  double totalBudget;
  double sleepHours;
  bool isZenqaMode;

  StudentProfile({
    required this.name,
    required this.universityName,
    required this.faculty,
    required this.major,
    required this.commuteHours,
    required this.commuteCost,
    required this.budgetType,
    required this.totalBudget,
    this.sleepHours = 7.5,
    this.isZenqaMode = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'universityName': universityName,
        'faculty': faculty,
        'major': major,
        'commuteHours': commuteHours,
        'commuteCost': commuteCost,
        'budgetType': budgetType,
        'totalBudget': totalBudget,
        'sleepHours': sleepHours,
        'isZenqaMode': isZenqaMode,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
        name: (json['name'] ?? '').toString(),
        universityName: (json['universityName'] ?? 'جامعة القاهرة').toString(),
        faculty: (json['faculty'] ?? 'كلية الهندسة').toString(),
        major: (json['major'] ?? '').toString(),
        commuteHours: (json['commuteHours'] as num?)?.toDouble() ?? 1.0,
        commuteCost: (json['commuteCost'] as num?)?.toDouble() ?? 30.0,
        budgetType: (json['budgetType'] ?? 'شهري').toString(),
        totalBudget: (json['totalBudget'] as num?)?.toDouble() ?? 2000.0,
        sleepHours: (json['sleepHours'] as num?)?.toDouble() ?? 7.5,
        isZenqaMode: json['isZenqaMode'] == true,
      );
}

class SubjectModel {
  String id;
  String name;
  String difficulty;
  int attended;
  int absent;
  int maxAbsences;

  SubjectModel({
    required this.id,
    required this.name,
    required this.difficulty,
    this.attended = 0,
    this.absent = 0,
    this.maxAbsences = 4,
  });

  int get remainingAbsences => (maxAbsences - absent).clamp(0, 99);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'difficulty': difficulty,
        'attended': attended,
        'absent': absent,
        'maxAbsences': maxAbsences,
      };

  factory SubjectModel.fromJson(Map<String, dynamic> json) => SubjectModel(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        difficulty: (json['difficulty'] ?? 'متوسطة').toString(),
        attended: (json['attended'] as num?)?.toInt() ?? 0,
        absent: (json['absent'] as num?)?.toInt() ?? 0,
        maxAbsences: (json['maxAbsences'] as num?)?.toInt() ?? 4,
      );
}

class ScheduleItem {
  String id;
  String day;
  String subjectName;
  String startTime;
  String endTime;
  String type; // محاضرة، سكشن، معمل

  ScheduleItem({
    required this.id,
    required this.day,
    required this.subjectName,
    required this.startTime,
    required this.endTime,
    this.type = 'محاضرة',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'subjectName': subjectName,
        'startTime': startTime,
        'endTime': endTime,
        'type': type,
      };

  factory ScheduleItem.fromJson(Map<String, dynamic> json) => ScheduleItem(
        id: (json['id'] ?? '').toString(),
        day: (json['day'] ?? 'السبت').toString(),
        subjectName: (json['subjectName'] ?? '').toString(),
        startTime: (json['startTime'] ?? '09:00 ص').toString(),
        endTime: (json['endTime'] ?? '11:00 ص').toString(),
        type: (json['type'] ?? 'محاضرة').toString(),
      );
}

class DeadlineItem {
  String id;
  String title;
  String subjectName;
  String type;
  String dueDateIso;
  bool isDone;

  DeadlineItem({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.type,
    required this.dueDateIso,
    this.isDone = false,
  });

  DateTime get dueDate => DateTime.tryParse(dueDateIso) ?? DateTime.now();

  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return target.difference(today).inDays;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subjectName': subjectName,
        'type': type,
        'dueDateIso': dueDateIso,
        'isDone': isDone,
      };

  factory DeadlineItem.fromJson(Map<String, dynamic> json) => DeadlineItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        subjectName: (json['subjectName'] ?? '').toString(),
        type: (json['type'] ?? 'أسايمنت').toString(),
        dueDateIso: (json['dueDateIso'] ?? DateTime.now().toIso8601String()).toString(),
        isDone: json['isDone'] == true,
      );
}

class LibraryFileItem {
  String id;
  String title;
  String subjectName;
  String filePath;
  String category;
  String addedAtIso;

  LibraryFileItem({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.filePath,
    required this.category,
    required this.addedAtIso,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subjectName': subjectName,
        'filePath': filePath,
        'category': category,
        'addedAtIso': addedAtIso,
      };

  factory LibraryFileItem.fromJson(Map<String, dynamic> json) => LibraryFileItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        subjectName: (json['subjectName'] ?? 'عام').toString(),
        filePath: (json['filePath'] ?? '').toString(),
        category: (json['category'] ?? 'محاضرات وسلايدات').toString(),
        addedAtIso: (json['addedAtIso'] ?? DateTime.now().toIso8601String()).toString(),
      );
}

class FlashcardItem {
  String id;
  String subjectName;
  String question;
  String answer;

  FlashcardItem({
    required this.id,
    required this.subjectName,
    required this.question,
    required this.answer,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectName': subjectName,
        'question': question,
        'answer': answer,
      };

  factory FlashcardItem.fromJson(Map<String, dynamic> json) => FlashcardItem(
        id: (json['id'] ?? '').toString(),
        subjectName: (json['subjectName'] ?? 'عام').toString(),
        question: (json['question'] ?? '').toString(),
        answer: (json['answer'] ?? '').toString(),
      );
}

class GpaCourse {
  String id;
  String name;
  int credits;
  String grade;

  GpaCourse({
    required this.id,
    required this.name,
    required this.credits,
    required this.grade,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'credits': credits,
        'grade': grade,
      };

  factory GpaCourse.fromJson(Map<String, dynamic> json) => GpaCourse(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        credits: (json['credits'] as num?)?.toInt() ?? 3,
        grade: (json['grade'] ?? 'A').toString(),
      );
}

class ExpenseItem {
  String id;
  String title;
  double amount;
  String dateIso;

  ExpenseItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.dateIso,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'dateIso': dateIso,
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
        id: (json['id'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        dateIso: (json['dateIso'] ?? DateTime.now().toIso8601String()).toString(),
      );
}