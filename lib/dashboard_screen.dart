import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';
import 'commute_mode_screen.dart';
import 'onboarding_screen.dart';
import 'tools_screens.dart';

class _PlanBlock {
  final String time;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _PlanBlock({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.bgColor,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tabIndex = 0;
  int _selectedDayIndex = (DateTime.now().weekday + 1) % 7;
  bool _loading = true;

  StudentProfile? _profile;
  List<SubjectModel> _subjects = [];
  List<ScheduleItem> _schedule = [];
  List<DeadlineItem> _deadlines = [];
  List<ExpenseItem> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final p = await AppStorage.loadProfile();
    final subs = await AppStorage.loadSubjects();
    final sched = await AppStorage.loadSchedule();
    final deads = await AppStorage.loadDeadlines();
    final exps = await AppStorage.loadExpenses();
    if (!mounted) return;
    setState(() {
      _profile = p;
      _subjects = subs;
      _schedule = sched;
      _deadlines = deads;
      _expenses = exps;
      _loading = false;
    });
  }

  Future<void> _openEditProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => OnboardingScreen(
          isEditing: true,
          onCompleted: () {
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
    await _loadAll();
  }

  Future<void> _toggleZenqaMode() async {
    final p = _profile;
    if (p == null) return;
    setState(() => p.isZenqaMode = !p.isZenqaMode);
    await AppStorage.saveProfile(p);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          p.isZenqaMode
              ? '🚨 تم تفعيل زنقة الكلاب Mode! لغينا الجدول العادي ورتبنا خطة الإنقاذ فوراً!'
              : '✅ رجعنا للجدول العادي الهادي.. بالتوفيق يا بطل!',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor:
            p.isZenqaMode ? const Color(0xFFDC2626) : const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _isToday(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return false;
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  Future<void> _addExpenseSheet() async {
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
                'تسجيل مصروف النهارده 💸',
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
                  hintText: 'مثلاً: ساندوتش / تصوير ورق / شاي',
                ),
                onChanged: (v) => title = v,
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ (بالجنيه)',
                  hintText: 'مثلاً: 35',
                ),
                onChanged: (v) => amountText = v,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final amt = double.tryParse(amountText.trim()) ?? 0;
                  if (amt <= 0) return;
                  final item = ExpenseItem(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: title.trim().isEmpty ? 'مصروف يومي' : title.trim(),
                    amount: amt,
                    dateIso: DateTime.now().toIso8601String(),
                  );
                  setState(() => _expenses.insert(0, item));
                  await AppStorage.saveExpenses(_expenses);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'خصم من مصروف النهارده',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteExpense(ExpenseItem item) async {
    setState(() => _expenses.remove(item));
    await AppStorage.saveExpenses(_expenses);
  }

  Future<void> _updateAttendance(
    SubjectModel sub, {
    int deltaAttended = 0,
    int deltaAbsent = 0,
  }) async {
    setState(() {
      final nextAtt = sub.attended + deltaAttended;
      final nextAbs = sub.absent + deltaAbsent;
      sub.attended = nextAtt < 0 ? 0 : nextAtt;
      sub.absent = nextAbs < 0 ? 0 : nextAbs;
    });
    await AppStorage.saveSubjects(_subjects);
  }

  Future<void> _toggleDeadlineDone(DeadlineItem item) async {
    setState(() => item.isDone = !item.isDone);
    await AppStorage.saveDeadlines(_deadlines);
  }

  Future<void> _deleteDeadline(DeadlineItem item) async {
    setState(() => _deadlines.remove(item));
    await AppStorage.saveDeadlines(_deadlines);
  }

  Future<void> _addDeadlineSheet() async {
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
                    'إضافة مهمة / كويز / امتحان 📌',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'العنوان',
                      hintText: 'مثلاً: كويز شابتر 2 أو تسليم البروجكت',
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
                  const SizedBox(height: 12),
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
                    icon: const Icon(Icons.calendar_month_rounded, size: 18),
                    label: Text(
                      'الموعد: ${dueDate.day}/${dueDate.month}/${dueDate.year}',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (title.trim().isEmpty) return;
                      final item = DeadlineItem(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        title: title.trim(),
                        subjectName: subject,
                        type: type,
                        dueDateIso: dueDate.toIso8601String(),
                      );
                      setState(() => _deadlines.add(item));
                      await AppStorage.saveDeadlines(_deadlines);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'حفظ المهمة',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  bool _isOnlineClass(ScheduleItem s) => s.type.contains('أونلاين');

  bool _hasCampusClassOnDay(String dayName) {
    final dayClasses = _schedule.where((s) => s.day == dayName).toList();
    return dayClasses.any((s) => !_isOnlineClass(s));
  }

  int _parseTimeToMinutes(String raw) {
    final clean = raw.trim();
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(clean);
    if (match == null) return -1;
    int hour = int.tryParse(match.group(1)!) ?? 0;
    final int minute = int.tryParse(match.group(2)!) ?? 0;
    final isPm = clean.contains('م') || clean.toLowerCase().contains('pm');
    final isAm = clean.contains('ص') || clean.toLowerCase().contains('am');
    if (isPm && hour < 12) hour += 12;
    if (isAm && hour == 12) hour = 0;
    return hour * 60 + minute;
  }

  String _formatGapDuration(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    if (h > 0 && m > 0) return '$h ساعة و $m دقيقة';
    if (h > 0) return '$h ساعة';
    return '$m دقيقة';
  }

  String _suggestGapActivity(int gapMins, bool isZenqa) {
    if (gapMins < 30) {
      return 'بريك سريع: اشرب حاجة، صلّي لو الأذان أذّن، وجهّز أدوات المحاضرة الجاية ☕';
    } else if (gapMins <= 75) {
      return isZenqa
          ? 'زنقة Mode 🚨: اقعد في المكتبة حل 3 مسائل أو راجع ملخص المحاضرة اللي فاتت فوراً!'
          : 'وقت مثالي لـ جلسة بومودورو 25 د + مراجعة Flashcards أو فطار/قهوة مع صحابك 📚☕';
    } else {
      return isZenqa
          ? 'فراغ طويل! انجز شابتر كامل في المكتبة أو اسأل دحيح AI في اللي مش فاهمه 🔥'
          : 'عندك وقت حلو: اتغدى وصلّي الظهر/العصر وخلّص شيت أو جزء من البروجكت في المكتبة 🍽️🕌';
    }
  }
  int _difficultyWeight(String d) {
    if (d.contains('نار')) return 4;
    if (d == 'صعبة') return 3;
    if (d == 'متوسطة') return 2;
    return 1;
  }

  List<_PlanBlock> _buildDayPlan(String dayName, int dayIdx) {
    final p = _profile!;
    final isZenqa = p.isZenqaMode;
    final dayClasses = _schedule.where((s) => s.day == dayName).toList();
    final urgentDeadlines = _deadlines.where((d) => !d.isDone).toList()
      ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    final sortedSubjects = [..._subjects]
      ..sort(
        (a, b) => _difficultyWeight(b.difficulty)
            .compareTo(_difficultyWeight(a.difficulty)),
      );

    final List<_PlanBlock> blocks = [];

    blocks.add(
      const _PlanBlock(
        time: '06:30 ص',
        title: 'صلاة الفجر والأذكار والفطار 🕌',
        subtitle: 'بداية يوم فيها بركة وطاقة للمذاكرة قبل الزحمة',
        icon: Icons.wb_twilight_rounded,
        color: Color(0xFF10B981),
        bgColor: Color(0x2610B981),
      ),
    );

    if (dayClasses.isNotEmpty) {
      final oneWay = (p.commuteHours / 2).toStringAsFixed(1);
      blocks.add(
        _PlanBlock(
          time: 'قبل المحاضرات',
          title: 'مواصلات الذهاب للكلية ($oneWay ساعة) 🚌',
          subtitle: 'افتح مود المواصلات: ورد القرآن + Flashcards بدل السكرول',
          icon: Icons.directions_bus_rounded,
          color: const Color(0xFF38BDF8),
          bgColor: const Color(0x2638BDF8),
        ),
      );

      for (final c in dayClasses) {
        blocks.add(
          _PlanBlock(
            time: '${c.startTime} - ${c.endTime}',
            title: '${c.type}: ${c.subjectName}',
            subtitle: 'ركّز وسجّل أهم النقط اللي الدكتور بيأكد عليها للامتحان',
            icon: Icons.school_rounded,
            color: const Color(0xFF6366F1),
            bgColor: const Color(0x266366F1),
          ),
        );
      }

      blocks.add(
        _PlanBlock(
          time: 'بعد الكلية',
          title: 'الرجوع + الغداء وصلاة الظهر والعصر 🍽️',
          subtitle: 'ريح جسمك نص ساعة وافصل تماماً قبل ما تبدأ جلسات الدح',
          icon: Icons.restaurant_rounded,
          color: const Color(0xFFF59E0B),
          bgColor: const Color(0x26F59E0B),
        ),
      );
    } else {
      blocks.add(
        const _PlanBlock(
          time: '10:00 ص',
          title: 'يوم إجازة من الكلية — فرصة ذهبية! 🌟',
          subtitle: 'مفيش مواصلات النهارده، تقدر تلم فيه المتراكم وتسبق دفعتك',
          icon: Icons.wb_sunny_rounded,
          color: Color(0xFFF59E0B),
          bgColor: Color(0x26F59E0B),
        ),
      );
    }

    if (isZenqa) {
      final target1 = urgentDeadlines.isNotEmpty
          ? '${urgentDeadlines.first.type}: ${urgentDeadlines.first.title} (${urgentDeadlines.first.subjectName})'
          : (sortedSubjects.isNotEmpty
              ? 'إنقاذ مادة: ${sortedSubjects.first.name}'
              : 'مراجعة أهم محاضرات الامتحان');

      final target2 = urgentDeadlines.length > 1
          ? '${urgentDeadlines[1].type}: ${urgentDeadlines[1].title} (${urgentDeadlines[1].subjectName})'
          : (sortedSubjects.length > 1
              ? 'إنقاذ مادة: ${sortedSubjects[1].name}'
              : 'حل امتحانات سابقة وشيتات');

      blocks.add(
        _PlanBlock(
          time: '04:30 م - 07:00 م',
          title: '🚨 جلسة إنقاذ 1: $target1',
          subtitle: 'زنقة الكلاب Mode: 3 جلسات بومودورو (45 د تركيز / 5 د راحة)',
          icon: Icons.local_fire_department_rounded,
          color: const Color(0xFFEF4444),
          bgColor: const Color(0x29EF4444),
        ),
      );
      blocks.add(
        const _PlanBlock(
          time: '07:00 م - 08:00 م',
          title: 'صلاة المغرب والعشاء + عشاء خفيف 🕌',
          subtitle: 'اشرب مية كتير وابعد عن الموبايل عشان تركيزك ميتشتتش',
          icon: Icons.mosque_rounded,
          color: Color(0xFF10B981),
          bgColor: Color(0x2610B981),
        ),
      );
      blocks.add(
        _PlanBlock(
          time: '08:00 م - 10:30 م',
          title: '🚨 جلسة إنقاذ 2: $target2',
          subtitle: 'ركز على النقط المضمونة والأسئلة المتكررة واستخدم دحيح AI لو وقفت في حاجة',
          icon: Icons.bolt_rounded,
          color: const Color(0xFFEF4444),
          bgColor: const Color(0x29EF4444),
        ),
      );
    } else {
      final primarySub = sortedSubjects.isNotEmpty
          ? sortedSubjects[dayIdx % sortedSubjects.length]
          : null;
      final secondarySub = sortedSubjects.length > 1
          ? sortedSubjects[(dayIdx + 1) % sortedSubjects.length]
          : primarySub;

      blocks.add(
        _PlanBlock(
          time: '05:00 م - 06:45 م',
          title: primarySub != null
              ? 'مذاكرة مركزة: ${primarySub.name} (${primarySub.difficulty})'
              : 'مذاكرة محاضرات اليوم 📖',
          subtitle: '3 جلسات بومودورو (25/5) + تلخيص أهم القوانين في Flashcards',
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF818CF8),
          bgColor: const Color(0x266366F1),
        ),
      );

      blocks.add(
        const _PlanBlock(
          time: '07:00 م - 08:00 م',
          title: 'صلاة المغرب والعشاء + عشاء وراحة 🕌',
          subtitle: 'اقعد مع أهلك أو خد بريك حقيقي بعيد عن الكتب',
          icon: Icons.mosque_rounded,
          color: Color(0xFF10B981),
          bgColor: Color(0x2610B981),
        ),
      );

      if (urgentDeadlines.isNotEmpty) {
        final d = urgentDeadlines.first;
        blocks.add(
          _PlanBlock(
            time: '08:00 م - 09:30 م',
            title: 'تجهيز ${d.type}: ${d.title}',
            subtitle:
                'مادة ${d.subjectName} — فاضل ${d.daysLeft < 0 ? 0 : d.daysLeft} يوم على الديدلاين',
            icon: Icons.assignment_late_rounded,
            color: const Color(0xFFF59E0B),
            bgColor: const Color(0x26F59E0B),
          ),
        );
      } else if (secondarySub != null) {
        blocks.add(
          _PlanBlock(
            time: '08:00 م - 09:30 م',
            title: 'حل تمارين ومراجعة: ${secondarySub.name}',
            subtitle: 'تثبيت الفهم وحل شيتات عشان متتزنقش ليلة الامتحان',
            icon: Icons.edit_note_rounded,
            color: const Color(0xFF38BDF8),
            bgColor: const Color(0x2638BDF8),
          ),
        );
      }
    }

    blocks.add(
      _PlanBlock(
        time: '11:00 م',
        title: 'وقت النوم (${p.sleepHours.toStringAsFixed(0)} ساعات) 🌙',
        subtitle: 'النوم الكويس بيثبّت المعلومات في دماغك أكتر من السهر على الفاضي',
        icon: Icons.bedtime_rounded,
        color: const Color(0xFFA78BFA),
        bgColor: const Color(0x26A78BFA),
      ),
    );

    return blocks;
  }

  Widget _buildHomeTab() {
    final p = _profile!;
    final uni = AppData.findUniversity(p.universityName);
    final String selectedDay = AppData.weekDays[_selectedDayIndex];
    final bool hasCampusForSelectedDay = _hasCampusClassOnDay(selectedDay);
    final double effectiveCommuteCost = hasCampusForSelectedDay ? p.commuteCost : 0.0;

    final int periodDays = p.budgetType == 'أسبوعي' ? 7 : 30;
    final double dailyGross = p.totalBudget / periodDays;
    final double dailyNet = dailyGross - effectiveCommuteCost;
    final todayExpenses = _expenses.where((e) => _isToday(e.dateIso)).toList();
    double spentToday = 0;
    for (final e in todayExpenses) {
      spentToday += e.amount;
    }
    final double remainingToday = dailyNet - spentToday;
    final double budgetRatio = dailyNet > 0
        ? (spentToday / dailyNet).clamp(0.0, 1.0).toDouble()
        : 1.0;

    final Color budgetBarColor = remainingToday < 0
        ? const Color(0xFFEF4444)
        : (budgetRatio > 0.75
            ? const Color(0xFFF59E0B)
            : const Color(0xFF10B981));

    final List<_PlanBlock> planBlocks =
        _buildDayPlan(selectedDay, _selectedDayIndex);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // بطاقة الطالب والجامعة
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: p.isZenqaMode
                  ? [const Color(0xFF7F1D1D), const Color(0xFF991B1B)]
                  : [const Color(0xFF1E293B), const Color(0xFF1E1B4B)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: p.isZenqaMode
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF334155),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: uni.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(uni.icon, color: Colors.white, size: 22),
                    Text(
                      uni.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أهلاً يا ${p.name} 👋',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${p.faculty} • ${p.major}',
                      style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      p.universityName,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // زرار زنقة الكلاب Mode الأحمر
        InkWell(
          onTap: _toggleZenqaMode,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: p.isZenqaMode
                    ? [const Color(0xFFDC2626), const Color(0xFFB91C1C)]
                    : [const Color(0xFF450A0A), const Color(0xFF7F1D1D)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFEF4444),
                width: p.isZenqaMode ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(255, 255, 255, 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.isZenqaMode
                            ? '🚨 زنقة الكلاب Mode شغّال الآن!'
                            : '🚨 زرار الطوارئ (زنقة الكلاب Mode)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.isZenqaMode
                            ? 'تم إلغاء الجدول العادي وتفعيل خطة الإنقاذ المركزة — اضغط للرجوع للوضع العادي'
                            : 'مراكم محاضرات وعندك امتحان بعد يومين؟ دوس هنا نعملك خطة إنقاذ مركزة فوراً!',
                        style: const TextStyle(
                          color: Color(0xFFFECACA),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: p.isZenqaMode,
                  
                  activeTrackColor: const Color(0xFF991B1B),
                  onChanged: (_) => _toggleZenqaMode(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // شريط المصروف المتبقي يومياً + خطة المصاريف
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'مصروفك اليومي المتبقي 💰',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addExpenseSheet,
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('سجّل مصروف'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  hasCampusForSelectedDay ? 'مصروفك الـ ${p.budgetType}: ${p.totalBudget.toStringAsFixed(0)} ج  •  مواصلات $selectedDay: ${effectiveCommuteCost.toStringAsFixed(0)} ج' : 'مصروفك الـ ${p.budgetType}: ${p.totalBudget.toStringAsFixed(0)} ج  •  مواصلات $selectedDay: 0 ج (أونلاين/إجازة 💻)',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _miniStat(
                        'صافي ليومك',
                        '${dailyNet.toStringAsFixed(0)} ج',
                        const Color(0xFF38BDF8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniStat(
                        'صرفت النهارده',
                        '${spentToday.toStringAsFixed(0)} ج',
                        const Color(0xFFF59E0B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniStat(
                        'فاضلك اليوم',
                        '${remainingToday.toStringAsFixed(0)} ج',
                        budgetBarColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: budgetRatio,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF0F172A),
                    valueColor: AlwaysStoppedAnimation<Color>(budgetBarColor),
                  ),
                ),
                if (remainingToday < 0) ...[
                  const SizedBox(height: 8),
                  const Text(
                    '⚠️ خلي بالك.. إنت عدّيت ميزانية النهارده، حاول توفّر بكرة عشان الشهر يكمل معاك!',
                    style: TextStyle(
                      color: Color(0xFFFCA5A5),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                if (todayExpenses.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Divider(color: Color(0xFF334155)),
                  ...todayExpenses.map(
                    (e) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '• ${e.title}',
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 13,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '${e.amount.toStringAsFixed(0)} ج',
                              style: const TextStyle(
                                color: Color(0xFFFBBF24),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: Color(0xFFEF4444),
                              ),
                              onPressed: () => _deleteExpense(e),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // الخطة الأسبوعية الذكية
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              p.isZenqaMode
                  ? 'خطة الإنقاذ المركزة 🔥'
                  : 'خطتك الأسبوعية الذكية 📅',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const Text(
              'تتجدد كل أسبوع ♻️',
              style: TextStyle(color: Color(0xFF10B981), fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppData.weekDays.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              return ChoiceChip(
                label: Text(AppData.weekDays[i]),
                selected: _selectedDayIndex == i,
                selectedColor: p.isZenqaMode
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF6366F1),
                onSelected: (_) => setState(() => _selectedDayIndex = i),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ...planBlocks.map(
          (b) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: b.bgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(b.icon, color: b.color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.time,
                          style: TextStyle(
                            color: b.color,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          b.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          b.subtitle,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
          Text(
            label,
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceAndDeadlinesTab() {
    final sortedDeadlines = [..._deadlines]
      ..sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        return a.daysLeft.compareTo(b.daysLeft);
      });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        const Text(
          'عداد الغياب والحرمان 📋',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'سجّل حضورك وغيابك في كل مادة عشان دحيح يحذرك قبل ما تدخل في حرمان!',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
        ),
        const SizedBox(height: 12),
        if (_subjects.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'مفيش مواد متسجلة.. اضغط على زر التعديل فوق عشان تضيف موادك.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          )
        else
          ..._subjects.map((sub) {
            final int rem = sub.remainingAbsences;
            String alertMsg;
            Color alertColor;
            if (rem == 0) {
              alertMsg =
                  '🚨 خطر حرمان! وصلت للحد الأقصى للغياب في مادة ${sub.name}';
              alertColor = const Color(0xFFEF4444);
            } else if (rem == 1) {
              alertMsg =
                  '⚠️ خلي بالك! فاضلك غياب واحد بس في مادة ${sub.name} وتاخد حرمان';
              alertColor = const Color(0xFFEF4444);
            } else if (rem == 2) {
              alertMsg =
                  '⚠️ خلي بالك فاضلك غيابين في مادة ${sub.name} وتاخد حرمان';
              alertColor = const Color(0xFFF59E0B);
            } else {
              alertMsg = '✅ وضعك في الأمان — فاضلك $rem غيابات مسموحة';
              alertColor = const Color(0xFF10B981);
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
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
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            sub.difficulty,
                            style: const TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'حضر: ${sub.attended}   •   غاب: ${sub.absent} / ${sub.maxAbsences}',
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: alertColor),
                      ),
                      child: Text(
                        alertMsg,
                        style: TextStyle(
                          color: alertColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _updateAttendance(sub, deltaAttended: 1),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('حضر +1'),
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
                                _updateAttendance(sub, deltaAbsent: 1),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('غاب +1'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        if (sub.absent > 0)
                          IconButton(
                            tooltip: 'تراجع عن غياب',
                            onPressed: () =>
                                _updateAttendance(sub, deltaAbsent: -1),
                            icon: const Icon(
                              Icons.undo_rounded,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'المهام والامتحانات والديدلاينات 📌',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addDeadlineSheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('إضافة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (sortedDeadlines.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'رايق! معندكش كويزات أو تسليمات متسجلة دلوقتي — اضغط "إضافة" أول ما ينزل أي ديدلاين.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          )
        else
          ...sortedDeadlines.map((d) {
            final int left = d.daysLeft;
            final String badge = d.isDone
                ? 'تم ✅'
                : left < 0
                    ? 'فات الموعد'
                    : left == 0
                        ? 'النهارده! 🔥'
                        : left == 1
                            ? 'بكرة! ⚠️'
                            : 'فاضل $left أيام';
            final Color badgeColor = d.isDone
                ? const Color(0xFF10B981)
                : (left <= 2
                    ? const Color(0xFFEF4444)
                    : const Color(0xFFF59E0B));

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Checkbox(
                  value: d.isDone,
                  activeColor: const Color(0xFF10B981),
                  onChanged: (_) => _toggleDeadlineDone(d),
                ),
                title: Text(
                  '${d.type}: ${d.title}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: d.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(
                  '${d.subjectName} • ${d.dueDate.day}/${d.dueDate.month}/${d.dueDate.year}',
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: badgeColor),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      onPressed: () => _deleteDeadline(d),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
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

    final p = _profile!;
    final List<Widget> tabs = [
      _buildHomeTab(),
      _buildAttendanceAndDeadlinesTab(),
      CommuteModeScreen(profile: p, subjects: _subjects),
      ToolsHubTab(profile: p, subjects: _subjects),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            p.isZenqaMode ? const Color(0xFF7F1D1D) : const Color(0xFF0F172A),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'دحيح',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
            ),
            if (p.isZenqaMode) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'زنقة 🔥',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'تعديل بياناتي وجدولي ومصروفي',
            icon: const Icon(Icons.edit_note_rounded, size: 28),
            onPressed: _openEditProfile,
          ),
        ],
      ),
      body: tabs[_tabIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0F172A),
        indicatorColor: const Color(0x386366F1),
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'الغياب والمهام',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            selectedIcon: Icon(Icons.directions_bus_rounded),
            label: 'المواصلات',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'الأدوات',
          ),
        ],
      ),
    );
  }
}