import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';
import 'commute_mode_screen.dart';
import 'onboarding_screen.dart';
import 'tools_screens.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tabIndex = 0;
  bool _loading = true;
  int _selectedDayIndex = 0;

  StudentProfile? _profile;
  List<SubjectModel> _subjects = [];
  List<ScheduleItem> _schedule = [];
  List<DeadlineItem> _deadlines = [];
  List<ExpenseItem> _expenses = [];

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = _todayWeekIndex();
    _loadAll();
  }

  int _todayWeekIndex() {
    // DateTime.weekday: Mon=1..Sat=6, Sun=7 -> weekDays: السبت=0..الجمعة=6
    final wd = DateTime.now().weekday;
    if (wd == DateTime.saturday) return 0;
    if (wd == DateTime.sunday) return 1;
    if (wd == DateTime.monday) return 2;
    if (wd == DateTime.tuesday) return 3;
    if (wd == DateTime.wednesday) return 4;
    if (wd == DateTime.thursday) return 5;
    return 6;
  }

  Future<void> _loadAll() async {
    final profile = await AppStorage.loadProfile();
    final subjects = await AppStorage.loadSubjects();
    final schedule = await AppStorage.loadSchedule();
    final deadlines = await AppStorage.loadDeadlines();
    final expenses = await AppStorage.loadExpenses();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _subjects = subjects;
      _schedule = schedule;
      _deadlines = deadlines;
      _expenses = expenses;
      _loading = false;
    });
  }

  Future<void> _toggleZenqaMode() async {
    if (_profile == null) return;
    setState(() {
      _profile!.isZenqaMode = !_profile!.isZenqaMode;
    });
    await AppStorage.saveProfile(_profile!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _profile!.isZenqaMode
              ? '🚨 تم تفعيل زنقة الكلاب Mode! لغينا الجدول العادي وعملنالك خطة إنقاذ مركزة!'
              : '✅ تم إيقاف زنقة الكلاب والرجوع لجدولك الطبيعي بالسلامة!',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: _profile!.isZenqaMode
            ? const Color(0xFFDC2626)
            : const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _updateAttendance(SubjectModel subject,
      {bool isAttend = true, bool isUndo = false}) async {
    setState(() {
      if (isUndo) {
        if (isAttend && subject.attended > 0) subject.attended--;
        if (!isAttend && subject.absent > 0) subject.absent--;
      } else {
        if (isAttend) {
          subject.attended++;
        } else {
          subject.absent++;
        }
      }
    });
    await AppStorage.saveSubjects(_subjects);
  }

  Future<void> _toggleDeadlineDone(DeadlineItem item) async {
    setState(() => item.isDone = !item.isDone);
    await AppStorage.saveDeadlines(_deadlines);
  }

  Future<void> _openAddDeadlineDialog() async {
    String title = '';
    String type = AppData.deadlineTypes.first;
    String subject = _subjects.isNotEmpty ? _subjects.first.name : 'عام';
    DateTime dueDate = DateTime.now().add(const Duration(days: 2));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'إضافة مهمة / امتحان جديد',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'عنوان المهمة أو الامتحان',
                      hintText: 'مثلاً: كويز فيزياء أو تسليم الشيت',
                    ),
                    onChanged: (v) => title = v,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: AppData.deadlineTypes.map((t) {
                      return ChoiceChip(
                        label: Text(t),
                        selected: type == t,
                        selectedColor: const Color(0xFFF59E0B),
                        onSelected: (_) => setModalState(() => type = t),
                      );
                    }).toList(),
                  ),
                  if (_subjects.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _subjects.map((s) {
                        return ChoiceChip(
                          label: Text(s.name),
                          selected: subject == s.name,
                          selectedColor: const Color(0xFF6366F1),
                          onSelected: (_) =>
                              setModalState(() => subject = s.name),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setModalState(() => dueDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(
                        'تاريخ التسليم: ${dueDate.day}/${dueDate.month}/${dueDate.year}'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (title.trim().isEmpty) return;
                      setState(() {
                        _deadlines.add(
                          DeadlineItem(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            title: title.trim(),
                            subjectName: subject,
                            type: type,
                            dueDateIso: dueDate.toIso8601String(),
                          ),
                        );
                      });
                      await AppStorage.saveDeadlines(_deadlines);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('إضافة',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openAddExpenseDialog() async {
    String title = '';
    String amountText = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'سجل مصروف جديد 💸',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'صرفت في إيه؟',
                  hintText: 'مثلاً: فطار، تصوير ورق، قهوة',
                ),
                onChanged: (v) => title = v,
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ بالجنيه',
                  hintText: 'مثلاً: 45',
                ),
                onChanged: (v) => amountText = v,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final val = double.tryParse(amountText.trim());
                  if (title.trim().isEmpty || val == null || val <= 0) return;
                  setState(() {
                    _expenses.insert(
                      0,
                      ExpenseItem(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        title: title.trim(),
                        amount: val,
                        dateIso: DateTime.now().toIso8601String(),
                      ),
                    );
                  });
                  await AppStorage.saveExpenses(_expenses);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('تسجيل المصروف',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  int _difficultyWeight(String diff) {
    if (diff.contains('نار')) return 4;
    if (diff == 'صعبة') return 3;
    if (diff == 'متوسطة') return 2;
    return 1;
  }

  List> _generateDayPlan(String day) {
    final profile = _profile!;
    final dayClasses = _schedule.where((s) => s.day == day).toList();
    final upcoming = _deadlines.where((d) => !d.isDone).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final sortedSubjects = List<SubjectModel>.from(_subjects)
      ..sort((a, b) =>
          _difficultyWeight(b.difficulty).compareTo(_difficultyWeight(a.difficulty)));

    final focusSubject1 = sortedSubjects.isNotEmpty
        ? sortedSubjects.first.name
        : 'مراجعة المحاضرات';
    final focusSubject2 = sortedSubjects.length > 1
        ? sortedSubjects[1].name
        : focusSubject1;

    if (profile.isZenqaMode) {
      final urgentTitle = upcoming.isNotEmpty
          ? '${upcoming.first.type}: ${upcoming.first.title} (${upcoming.first.subjectName})'
          : 'أصعب مادة ($focusSubject1)';
      return [
        {
          'time': '05:00 ص',
          'title': 'صلاة الفجر + بداية خطة الإنقاذ 🚨',
          'detail': 'فطار خفيف وكوباية قهوة وابدأ بأهم أجزاء الامتحان.',
          'tag': 'إنقاذ',
        },
        {
          'time': '06:30 ص - 10:30 ص',
          'title': 'بلوك إنقاذ 1: $urgentTitle',
          'detail': '4 جلسات بومودورو مركزة (ملخصات + امتحانات السنين اللي فاتت بس).',
          'tag': 'أولوية قصوى',
        },
        if (dayClasses.isNotEmpty)
          {
            'time': 'وقت الكلية',
            'title': 'محاضرات اليوم (${dayClasses.length}) — احضر المهم بس',
            'detail': dayClasses
                .map((c) => '${c.subjectName} (${c.startTime})')
                .join(' • '),
            'tag': 'الكلية',
          },
        {
          'time': 'الظهر + العصر',
          'title': 'الصلاة + غداء سريع + قيلولة 25 دقيقة',
          'detail': 'اشرب ميه كويس عشان تركيزك ميقعش في الزنقة.',
          'tag': 'صلاة وراحة',
        },
        {
          'time': '04:30 م - 08:30 م',
          'title': 'بلوك إنقاذ 2: حل مسائل ومراجعة $focusSubject2',
          'detail': 'اقفل السوشيال ميديا تماماً وركز على أسئلة المحاضرات.',
          'tag': 'تركيز ناري',
        },
        {
          'time': 'المغرب + العشاء',
          'title': 'الصلاة + عشاء خفيف + مراجعة Flashcards',
          'detail': 'ثبّت القوانين والتعريفات قبل ما تنام.',
          'tag': 'ختام',
        },
        {
          'time': '11:30 م',
          'title': 'نوم إجباري (6.5 - 7 ساعات)',
          'detail': 'التطبيق من غير نوم بيطير المعلومات.. نام واصحى فايق!',
          'tag': 'نوم',
        },
      ];
    }

    // الخطة الأسبوعية الطبيعية
    final plan = >[
      {
        'time': '05:15 ص',
        'title': 'صلاة الفجر + أذكار الصباح + فطار',
        'detail': 'بداية يومك بالبركة بتفرق في تركيزك طول اليوم.',
        'tag': 'صلاة',
      },
    ];

    if (dayClasses.isNotEmpty) {
      plan.add({
        'time': 'قبل الكلية',
        'title': 'مواصلات الذهاب (${(profile.commuteHours / 2).toStringAsFixed(1)} س)',
        'detail': 'شغّل مود المواصلات وراجع Flashcards أو أذكار الطريق.',
        'tag': 'مواصلات',
      });
      for (final c in dayClasses) {
        plan.add({
          'time': '${c.startTime} - ${c.endTime}',
          'title': '${c.type}: ${c.subjectName}',
          'detail': 'متنساش تسجل حضورك في عداد الغياب بعد ما تخلص!',
          'tag': 'كلية',
        });
      }
      plan.add({
        'time': 'بعد الكلية',
        'title': 'مواصلات الرجوع + صلاة الظهر/العصر + غداء وراحة',
        'detail': 'افصل ساعة عشان مخك يرتاح وتعرف تذاكر بنشاط.',
        'tag': 'راحة وأكل',
      });
    } else {
      plan.add({
        'time': '09:30 ص - 12:00 م',
        'title': 'جلسة مذاكرة صباحية: $focusSubject1',
        'detail': 'مادة محتاجة تركيز عالي.. خدها بـ 3 جلسات بومودورو.',
        'tag': 'مذاكرة',
      });
      plan.add({
        'time': '12:30 م - 02:30 م',
        'title': 'صلاة الظهر + غداء + راحة',
        'detail': 'اشرب ميه كويس وافصل شوية عن المذاكرة.',
        'tag': 'صلاة وأكل',
      });
    }

    plan.add({
      'time': '05:00 م - 07:00 م',
      'title': upcoming.isNotEmpty
          ? 'تجهيز ${upcoming.first.type}: ${upcoming.first.title}'
          : 'مراجعة وتطبيق على $focusSubject2',
      'detail': upcoming.isNotEmpty
          ? 'مادة ${upcoming.first.subjectName} — متبقي ${upcoming.first.daysLeft} يوم على الديدلاين.'
          : 'حل شيت أو لخص المحاضرة اللي فاتت.',
      'tag': 'إنجاز',
    });

    plan.add({
      'time': 'المغرب + العشاء',
      'title': 'الصلاة + عشاء + وقت شخصي',
      'detail': 'عيش حياتك شوية.. اقعد مع أهلك أو صحابك.',
      'tag': 'صلاة وراحة',
    });

    plan.add({
      'time': '11:00 م',
      'title': 'نوم منتظم (${profile.sleepHours} ساعة)',
      'detail': 'جهّز شنطتك وهدومك لبكرة عشان تصحى رايق.',
      'tag': 'نوم',
    });

    return plan;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_profile == null) {
      return OnboardingScreen(
        onCompleted: () => _loadAll(),
      );
    }

    final profile = _profile!;
    final uni = AppData.findUniversity(profile.universityName);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: profile.isZenqaMode
            ? const Color(0xFF7F1D1D)
            : const Color(0xFF0F172A),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: uni.color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                uni.code,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً يا ${profile.name} 👋',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${profile.faculty} • ${profile.major}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'تعديل بياناتي وجدولي',
            icon: const Icon(Icons.edit_note_rounded),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OnboardingScreen(
                    isEditing: true,
                    onCompleted: () => Navigator.of(context).pop(),
                  ),
                ),
              );
              _loadAll();
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildHomeTab(profile),
          _buildAttendanceAndDeadlinesTab(),
          CommuteModeScreen(profile: profile, subjects: _subjects),
          _buildToolsTabPlaceholder(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0F172A),
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_rounded),
            label: 'خطتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_rounded),
            label: 'الغياب والمهام',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_bus_rounded),
            label: 'المواصلات',
          ),
          NavigationDestination(
            icon: Icon(Icons.apps_rounded),
            label: 'الأدوات والـ AI',
          ),
        ],
      ),
    );
  }

  // ==================== التبويب 1: الخطة + زنقة الكلاب + المصاريف ====================

  Widget _buildHomeTab(StudentProfile profile) {
    final selectedDay = AppData.weekDays[_selectedDayIndex];
    final dayPlan = _generateDayPlan(selectedDay);

    // حساب المصاريف
    final studyDays = _schedule.map((e) => e.day).toSet().length;
    final daysPerWeek = studyDays > 0 ? studyDays : 5;
    final periodTransport = profile.budgetType == 'شهري'
        ? profile.commuteCost * daysPerWeek * 4
        : profile.commuteCost * daysPerWeek;
    final totalLogged = _expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final remainingBudget =
        (profile.totalBudget - periodTransport - totalLogged)
            .clamp(0.0, 999999.0);
    final periodDays = profile.budgetType == 'شهري' ? 30 : 7;
    final dailyAllowed =
        ((profile.totalBudget - periodTransport).clamp(0.0, 999999.0)) /
            periodDays;

    // تنبيهات الغياب الخطيرة
    final dangerSubjects =
        _subjects.where((s) => s.remainingAbsences <= 2).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // زرار زنقة الكلاب الأحمر
        InkWell(
          onTap: _toggleZenqaMode,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: profile.isZenqaMode
                    ? [const Color(0xFFDC2626), const Color(0xFF991B1B)]
                    : [const Color(0xFF450A0A), const Color(0xFF7F1D1D)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFEF4444),
                width: profile.isZenqaMode ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  profile.isZenqaMode
                      ? Icons.local_fire_department_rounded
                      : Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 36,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.isZenqaMode
                            ? '🚨 زنقة الكلاب شغالة دلوقتي!'
                            : 'زرار الطوارئ: زنقة الكلاب Mode 🔥',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        profile.isZenqaMode
                            ? 'خطة الإنقاذ مفعّلة لأقرب امتحان — اضغط هنا للرجوع للجدول العادي'
                            : 'راكمت محاضرات والامتحان قرب؟ اضغط هنا وهنعملك خطة إنقاذ فورية!',
                        style: const TextStyle(
                          color: Color(0xFFFECACA),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // تنبيه حرمان الغياب لو موجود
        if (dangerSubjects.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color.fromRGBO(245, 158, 11, 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: dangerSubjects.map((sub) {
                final text = sub.remainingAbsences == 0
                    ? '🚨 خطر! وصلت للحد الأقصى للغياب في مادة "${sub.name}"!'
                    : '⚠️ خلي بالك فاضلك ${sub.remainingAbsences} غياب في مادة "${sub.name}" وتاخد حرمان!';
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Color(0xFFFDE68A),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // كارت خطة المصاريف
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'خطة المصروف (${profile.budgetType}) 💰',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _openAddExpenseDialog,
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('سجل مصروف'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _miniStat('المتاح يومياً',
                          '${dailyAllowed.toStringAsFixed(0)} ج',
                          const Color(0xFF38BDF8)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniStat('المواصلات',
                          '${periodTransport.toStringAsFixed(0)} ج',
                          const Color(0xFFF59E0B)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniStat('المتبقي صافي',
                          '${remainingBudget.toStringAsFixed(0)} ج',
                          const Color(0xFF10B981)),
                    ),
                  ],
                ),
                if (_expenses.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'آخر مصروف: ${_expenses.first.title} (${_expenses.first.amount.toStringAsFixed(0)} ج) • إجمالي المسجل: ${totalLogged.toStringAsFixed(0)} ج',
                    style: const TextStyle(
                        color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // الخطة الأسبوعية الذكية
        Text(
          profile.isZenqaMode
              ? 'خطة الإنقاذ ليوم $selectedDay 🔥'
              : 'خطتك الأسبوعية الذكية 🗓️',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppData.weekDays.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final active = i == _selectedDayIndex;
              return ChoiceChip(
                label: Text(AppData.weekDays[i]),
                selected: active,
                selectedColor: profile.isZenqaMode
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF6366F1),
                onSelected: (_) => setState(() => _selectedDayIndex = i),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        ...dayPlan.map((slot) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(99, 102, 241, 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        slot['time']!,
                        style: const TextStyle(
                          color: Color(0xFF38BDF8),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            slot['title']!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            slot['detail']!,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }

  // ==================== التبويب 2: عداد الغياب والديدلاينات ====================

  Widget _buildAttendanceAndDeadlinesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'عداد الغياب وتنبيهات الحرمان ⚠️',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        if (_subjects.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'مفيش مواد متضافة لسه.. اضغط على أيقونة التعديل فوق عشان تضيف موادك.',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          )
        else
          ..._subjects.map((sub) {
            final rem = sub.remainingAbsences;
            final isDanger = rem <= 2;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDanger
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF334155),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            sub.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(99, 102, 241, 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            sub.difficulty,
                            style: const TextStyle(
                                color: Color(0xFF38BDF8), fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'حضرت: ${sub.attended}  •  غبت: ${sub.absent} من ${sub.maxAbsences}',
                      style: const TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rem == 0
                          ? '🚨 وصلت لحد الحرمان في المادة دي! متغيبش تاني!'
                          : rem <= 2
                              ? '⚠️ خلي بالك فاضلك $rem غياب في مادة ${sub.name} وتاخد حرمان!'
                              : '✅ في الأمان (فاضلك $rem غيابات متاحة)',
                      style: TextStyle(
                        color: isDanger
                            ? const Color(0xFFFCA5A5)
                            : const Color(0xFF10B981),
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _updateAttendance(sub, isAttend: true),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('حضرت (+1)'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _updateAttendance(sub, isAttend: false),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('غبت (+1)'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'تراجع عن غياب',
                          onPressed: sub.absent > 0
                              ? () => _updateAttendance(sub,
                                  isAttend: false, isUndo: true)
                              : null,
                          icon: const Icon(Icons.undo_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 20),

        // جدول المهام والديدلاينات
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'المهام والامتحانات القادمة 📌',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextButton.icon(
              onPressed: _openAddDeadlineDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('مهمة جديدة'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_deadlines.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'مفيش مهام أو امتحانات مسجلة حالياً.. رايق! 😎',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          )
        else
          ..._deadlines.map((d) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: d.isDone,
                  onChanged: (_) => _toggleDeadlineDone(d),
                  activeColor: const Color(0xFF10B981),
                  title: Text(
                    '${d.type}: ${d.title}',
                    style: TextStyle(
                      decoration: d.isDone ? TextDecoration.lineThrough : null,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${d.subjectName} • الموعد: ${d.dueDate.day}/${d.dueDate.month}/${d.dueDate.year} (${d.daysLeft >= 0 ? 'فاضل ${d.daysLeft} يوم' : 'عدّى الموعد'})',
                    style: const TextStyle(
                        color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                ),
              )),
      ],
    );
  }

  // ==================== التبويب 4: الأدوات (هنركّبهم في الخطوة 6) ====================

Widget _buildToolsTabPlaceholder() {
  return ToolsHubTab(profile: _profile!, subjects: _subjects);
}