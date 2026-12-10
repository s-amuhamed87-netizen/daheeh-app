import 'package:flutter/material.dart';

class UniversityInfo {
  final String name;
  final String code;
  final Color color;
  final IconData icon;
  final bool isAzhar;

  const UniversityInfo({
    required this.name,
    required this.code,
    required this.color,
    required this.icon,
    this.isAzhar = false,
  });
}

class StudentProfile {
  String name;
  String universityName;
  String faculty;
  String major;
  double commuteHours;
  double commuteCost;
  String budgetType; // شهري أو أسبوعي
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
    this.sleepHours = 7.0,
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

  factory StudentProfile.fromJson(Map<String, dynamic> j) => StudentProfile(
        name: (j['name'] ?? '').toString(),
        universityName: (j['universityName'] ?? '').toString(),
        faculty: (j['faculty'] ?? '').toString(),
        major: (j['major'] ?? '').toString(),
        commuteHours: (j['commuteHours'] as num?)?.toDouble() ?? 1.5,
        commuteCost: (j['commuteCost'] as num?)?.toDouble() ?? 20.0,
        budgetType: (j['budgetType'] ?? 'شهري').toString(),
        totalBudget: (j['totalBudget'] as num?)?.toDouble() ?? 1500.0,
        sleepHours: (j['sleepHours'] as num?)?.toDouble() ?? 7.0,
        isZenqaMode: j['isZenqaMode'] == true,
      );
}

class SubjectModel {
  final String id;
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

  int get remainingAbsences {
    final rem = maxAbsences - absent;
    return rem < 0 ? 0 : rem;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'difficulty': difficulty,
        'attended': attended,
        'absent': absent,
        'maxAbsences': maxAbsences,
      };

  factory SubjectModel.fromJson(Map<String, dynamic> j) => SubjectModel(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        difficulty: (j['difficulty'] ?? 'متوسطة').toString(),
        attended: (j['attended'] as num?)?.toInt() ?? 0,
        absent: (j['absent'] as num?)?.toInt() ?? 0,
        maxAbsences: (j['maxAbsences'] as num?)?.toInt() ?? 4,
      );
}

class ScheduleItem {
  final String id;
  String day;
  String subjectName;
  String type;
  String startTime;
  String endTime;

  ScheduleItem({
    required this.id,
    required this.day,
    required this.subjectName,
    required this.type,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'subjectName': subjectName,
        'type': type,
        'startTime': startTime,
        'endTime': endTime,
      };

  factory ScheduleItem.fromJson(Map<String, dynamic> j) => ScheduleItem(
        id: (j['id'] ?? '').toString(),
        day: (j['day'] ?? 'السبت').toString(),
        subjectName: (j['subjectName'] ?? '').toString(),
        type: (j['type'] ?? 'محاضرة').toString(),
        startTime: (j['startTime'] ?? '09:00 ص').toString(),
        endTime: (j['endTime'] ?? '11:00 ص').toString(),
      );
}

class DeadlineItem {
  final String id;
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

  factory DeadlineItem.fromJson(Map<String, dynamic> j) => DeadlineItem(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        subjectName: (j['subjectName'] ?? '').toString(),
        type: (j['type'] ?? 'كويز').toString(),
        dueDateIso: (j['dueDateIso'] ?? DateTime.now().toIso8601String())
            .toString(),
        isDone: j['isDone'] == true,
      );
}

class ExpenseItem {
  final String id;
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

  factory ExpenseItem.fromJson(Map<String, dynamic> j) => ExpenseItem(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        amount: (j['amount'] as num?)?.toDouble() ?? 0.0,
        dateIso:
            (j['dateIso'] ?? DateTime.now().toIso8601String()).toString(),
      );
}

class LibraryFileItem {
  final String id;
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

  factory LibraryFileItem.fromJson(Map<String, dynamic> j) => LibraryFileItem(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        subjectName: (j['subjectName'] ?? 'عام').toString(),
        filePath: (j['filePath'] ?? '').toString(),
        category: (j['category'] ?? 'سلايدات').toString(),
        addedAtIso:
            (j['addedAtIso'] ?? DateTime.now().toIso8601String()).toString(),
      );
}

class GpaCourse {
  final String id;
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

  factory GpaCourse.fromJson(Map<String, dynamic> j) => GpaCourse(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        credits: (j['credits'] as num?)?.toInt() ?? 3,
        grade: (j['grade'] ?? 'A').toString(),
      );
}

class FlashcardItem {
  final String id;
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

  factory FlashcardItem.fromJson(Map<String, dynamic> j) => FlashcardItem(
        id: (j['id'] ?? '').toString(),
        subjectName: (j['subjectName'] ?? 'عام').toString(),
        question: (j['question'] ?? '').toString(),
        answer: (j['answer'] ?? '').toString(),
      );
}

class AppData {
  static const List<UniversityInfo> universities = [
    UniversityInfo(
      name: 'جامعة الأزهر',
      code: 'AZU',
      color: Color(0xFF047857),
      icon: Icons.mosque_rounded,
      isAzhar: true,
    ),
    UniversityInfo(
      name: 'جامعة القاهرة',
      code: 'CU',
      color: Color(0xFF1D4ED8),
      icon: Icons.account_balance_rounded,
    ),
    UniversityInfo(
      name: 'جامعة عين شمس',
      code: 'ASU',
      color: Color(0xFF0369A1),
      icon: Icons.school_rounded,
    ),
    UniversityInfo(
      name: 'جامعة حلوان',
      code: 'HU',
      color: Color(0xFF0F766E),
      icon: Icons.architecture_rounded,
    ),
    UniversityInfo(
      name: 'جامعة المنصورة',
      code: 'MANS',
      color: Color(0xFF1E40AF),
      icon: Icons.local_hospital_rounded,
    ),
    UniversityInfo(
      name: 'جامعة الزقازيق',
      code: 'ZU',
      color: Color(0xFFB45309),
      icon: Icons.auto_stories_rounded,
    ),
    UniversityInfo(
      name: 'جامعة بنها',
      code: 'BU',
      color: Color(0xFF0E7490),
      icon: Icons.school_outlined,
    ),
    UniversityInfo(
      name: 'جامعة الإسكندرية',
      code: 'ALEXU',
      color: Color(0xFF0284C7),
      icon: Icons.waves_rounded,
    ),
    UniversityInfo(
      name: 'جامعة أسيوط',
      code: 'AUN',
      color: Color(0xFF15803D),
      icon: Icons.account_balance_outlined,
    ),
    UniversityInfo(
      name: 'جامعة قناة السويس',
      code: 'SCU',
      color: Color(0xFF0369A1),
      icon: Icons.sailing_rounded,
    ),
    UniversityInfo(
      name: 'جامعة طنطا',
      code: 'TU',
      color: Color(0xFF4338CA),
      icon: Icons.menu_book_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة الحديثة للتكنولوجيا والمعلومات',
      code: 'MTI',
      color: Color(0xFF2563EB),
      icon: Icons.computer_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة الأمريكية بالقاهرة',
      code: 'AUC',
      color: Color(0xFF1E3A8A),
      icon: Icons.stars_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة البريطانية في مصر',
      code: 'BUE',
      color: Color(0xFFB91C1C),
      icon: Icons.workspace_premium_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة الألمانية بالقاهرة',
      code: 'GUC',
      color: Color(0xFFD97706),
      icon: Icons.precision_manufacturing_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة الفرنسية في مصر',
      code: 'UFE',
      color: Color(0xFF1D4ED8),
      icon: Icons.public_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة المصرية الروسية',
      code: 'ERU',
      color: Color(0xFFDC2626),
      icon: Icons.biotech_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة الصينية بالقاهرة',
      code: 'ECU',
      color: Color(0xFF991B1B),
      icon: Icons.language_rounded,
    ),
    UniversityInfo(
      name: 'الجامعة المصرية اليابانية',
      code: 'E-JUST',
      color: Color(0xFFBE123C),
      icon: Icons.science_rounded,
    ),
    UniversityInfo(
      name: 'جامعة مصر للعلوم والتكنولوجيا',
      code: 'MUST',
      color: Color(0xFF047857),
      icon: Icons.hub_rounded,
    ),
    UniversityInfo(
      name: 'جامعة زويل للعلوم والتكنولوجيا',
      code: 'ZC',
      color: Color(0xFF0284C7),
      icon: Icons.rocket_launch_rounded,
    ),
    UniversityInfo(
      name: 'جامعة الجلالة',
      code: 'GU',
      color: Color(0xFF0F766E),
      icon: Icons.terrain_rounded,
    ),
    UniversityInfo(
      name: 'جامعة الملك سلمان الدولية',
      code: 'KSIU',
      color: Color(0xFF166534),
      icon: Icons.landscape_rounded,
    ),
    UniversityInfo(
      name: 'جامعة بدر',
      code: 'BUC',
      color: Color(0xFF6D28D9),
      icon: Icons.domain_rounded,
    ),
    UniversityInfo(
      name: 'جامعة سيناء',
      code: 'SU',
      color: Color(0xFFC2410C),
      icon: Icons.wb_sunny_rounded,
    ),
    UniversityInfo(
      name: 'جامعة 6 أكتوبر',
      code: 'O6U',
      color: Color(0xFF4F46E5),
      icon: Icons.school_rounded,
    ),
    UniversityInfo(
      name: 'جامعة المستقبل',
      code: 'FUE',
      color: Color(0xFF9F1239),
      icon: Icons.trending_up_rounded,
    ),
    UniversityInfo(
      name: 'جامعة النيل',
      code: 'NU',
      color: Color(0xFF0369A1),
      icon: Icons.water_rounded,
    ),
    UniversityInfo(
      name: 'جامعة مصر للمعلوماتية',
      code: 'EUI',
      color: Color(0xFF3730A3),
      icon: Icons.memory_rounded,
    ),
    UniversityInfo(
      name: 'جامعة أكتوبر للعلوم الحديثة والآداب',
      code: 'MSA',
      color: Color(0xFF0D9488),
      icon: Icons.psychology_rounded,
    ),
    UniversityInfo(
      name: 'جامعة أخرى',
      code: 'OTHER',
      color: Color(0xFF475569),
      icon: Icons.school_outlined,
    ),
  ];

  static UniversityInfo findUniversity(String name) {
    for (final u in universities) {
      if (u.name == name) return u;
    }
    return universities.last;
  }

  static const List<String> generalFaculties = [
    'طب بشري',
    'طب أسنان',
    'صيدلة',
    'علاج طبيعي',
    'تمريض',
    'طب بيطري',
    'هندسة',
    'حاسبات ومعلومات / ذكاء اصطناعي',
    'علوم',
    'تخطيط عمراني',
    'فنون جميلة',
    'فنون تطبيقية',
    'تجارة / إدارة أعمال',
    'حقوق',
    'اقتصاد وعلوم سياسية',
    'إعلام',
    'ألسن / لغات وترجمة',
    'آداب',
    'تربية',
    'تربية نوعية',
    'تربية رياضية',
    'زراعة',
    'سياحة وفنادق',
    'آثار',
    'خدمة اجتماعية',
    'علوم صحية تطبيقية',
    'كلية أخرى',
  ];

  static const List<String> azharOnlyFaculties = [
    'أصول الدين',
    'الشريعة والقانون',
    'اللغة العربية',
    'الدراسات الإسلامية والعربية',
    'الدعوة الإسلامية',
    'القرآن الكريم للقراءات وعلومها',
    'العلوم الإسلامية للوافدين',
  ];

  static List<String> facultiesForUniversity(String uniName) {
    final uni = findUniversity(uniName);
    if (uni.isAzhar) {
      return [...azharOnlyFaculties, ...generalFaculties];
    }
    return generalFaculties;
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

  static const List<String> difficulties = [
    'سهلة',
    'متوسطة',
    'صعبة',
    'نار 🔥',
  ];

  static const List<String> classTypes = ['محاضرة', 'سكشن', 'معمل', 'أونلاين 💻'];

  static const List<String> deadlineTypes = [
    'كويز',
    'أسايمنت',
    'بروجكت',
    'ميدتيرم',
    'فاينل',
    'تاسك',
  ];

  static const List<String> libraryCategories = [
    'سلايدات',
    'ملخص',
    'كتاب',
    'امتحانات سابقة',
    'شيتات',
  ];

  static const List<String> azkarList = [
    'سبحان الله وبحمده، سبحان الله العظيم',
    'اللهم صلِّ وسلم وبارك على سيدنا محمد',
    'أستغفر الله العظيم وأتوب إليه',
    'لا حول ولا قوة إلا بالله العلي العظيم',
    'لا إله إلا أنت سبحانك إني كنت من الظالمين',
    'الحمد لله حمداً كثيراً طيباً مباركاً فيه',
  ];

  static const List<String> motivationalPhrases = [
    'يلا يا بطل.. الامتياز مستنيك ومش هيمسك نفسه! 🚀',
    'كوباية الشاي الحلوة وسمّي الله.. النهارده يوم الدح! ☕🔥',
    'المذاكرة دلوقتي راحة ليلة الامتحان.. شد حيلك يا دحيح! 💪',
    'مفيش مادة صعبة على اللي بينظّم وقته.. يلا نكسر الدنيا! ✨',
  ];
}