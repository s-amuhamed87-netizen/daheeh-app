import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onCompleted;
  final bool isEditing;

  const OnboardingScreen({
    super.key,
    required this.onCompleted,
    this.isEditing = false,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _saving = false;

  final _nameCtrl = TextEditingController();
  final _majorCtrl = TextEditingController();
  final _commuteHoursCtrl = TextEditingController(text: '1.5');
  final _commuteCostCtrl = TextEditingController(text: '30');
  final _budgetCtrl = TextEditingController(text: '2000');
  final _sleepHoursCtrl = TextEditingController(text: '7.5');

  String? _selectedUniversity;
  String? _selectedFaculty;
  String _budgetType = 'شهري';

  List<SubjectModel> _subjects = [];
  List<ScheduleItem> _schedule = [];
  List<DeadlineItem> _deadlines = [];

  static const List<String> _stepTitles = [
    'بياناتك الأساسية',
    'جدول موادك',
    'جدول المحاضرات',
    'المواصلات والمصروف',
    'المهام والامتحانات',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadExistingData();
    }
  }

  Future<void> _loadExistingData() async {
    final profile = await AppStorage.loadProfile();
    final subjects = await AppStorage.loadSubjects();
    final schedule = await AppStorage.loadSchedule();
    final deadlines = await AppStorage.loadDeadlines();
    if (!mounted) return;
    setState(() {
      if (profile != null) {
        _nameCtrl.text = profile.name;
        _selectedUniversity = profile.universityName;
        _selectedFaculty = profile.faculty;
        _majorCtrl.text = profile.major;
        _commuteHoursCtrl.text = profile.commuteHours.toString();
        _commuteCostCtrl.text = profile.commuteCost.toStringAsFixed(0);
        _budgetType = profile.budgetType;
        _budgetCtrl.text = profile.totalBudget.toStringAsFixed(0);
        _sleepHoursCtrl.text = profile.sleepHours.toString();
      }
      _subjects = subjects;
      _schedule = schedule;
      _deadlines = deadlines;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _majorCtrl.dispose();
    _commuteHoursCtrl.dispose();
    _commuteCostCtrl.dispose();
    _budgetCtrl.dispose();
    _sleepHoursCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor:
            isError ? const Color(0xFFDC2626) : const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _validateCurrentStep() {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty) {
        _showMsg('اكتب اسمك الأول يا بطل');
        return false;
      }
      if (_selectedUniversity == null) {
        _showMsg('اختار جامعتك من القائمة');
        return false;
      }
      if (_selectedFaculty == null) {
        _showMsg('اختار كليتك الأول');
        return false;
      }
      if (_majorCtrl.text.trim().isEmpty) {
        _showMsg('اكتب تخصصك أو الفرقة بتاعتك');
        return false;
      }
    } else if (_step == 1) {
      if (_subjects.isEmpty) {
        _showMsg('ضيف مادة واحدة على الأقل عشان نبني خطتك');
        return false;
      }
    } else if (_step == 3) {
      final budget = double.tryParse(_budgetCtrl.text.trim());
      final commuteH = double.tryParse(_commuteHoursCtrl.text.trim());
      final commuteC = double.tryParse(_commuteCostCtrl.text.trim());
      if (commuteH == null || commuteH < 0) {
        _showMsg('اكتب عدد ساعات المواصلات برقم صحيح (مثلاً 1.5)');
        return false;
      }
      if (commuteC == null || commuteC < 0) {
        _showMsg('اكتب تكلفة المواصلات اليومية برقم صحيح');
        return false;
      }
      if (budget == null || budget <= 0) {
        _showMsg('اكتب مصروفك برقم صحيح');
        return false;
      }
    }
    return true;
  }

  Future<void> _saveEverything() async {
    if (!_validateCurrentStep()) return;
    setState(() => _saving = true);

    final oldProfile = await AppStorage.loadProfile();
    final profile = StudentProfile(
      name: _nameCtrl.text.trim(),
      universityName: _selectedUniversity ?? AppData.universities.last.name,
      faculty: _selectedFaculty ?? 'كلية أخرى',
      major: _majorCtrl.text.trim(),
      commuteHours: double.tryParse(_commuteHoursCtrl.text.trim()) ?? 1.0,
      commuteCost: double.tryParse(_commuteCostCtrl.text.trim()) ?? 0.0,
      budgetType: _budgetType,
      totalBudget: double.tryParse(_budgetCtrl.text.trim()) ?? 1000.0,
      sleepHours: double.tryParse(_sleepHoursCtrl.text.trim()) ?? 7.5,
      isZenqaMode: oldProfile?.isZenqaMode ?? false,
    );

    await AppStorage.saveProfile(profile);
    await AppStorage.saveSubjects(_subjects);
    await AppStorage.saveSchedule(_schedule);
    await AppStorage.saveDeadlines(_deadlines);

    if (!mounted) return;
    setState(() => _saving = false);
    widget.onCompleted();
  }

  String _formatTime(TimeOfDay t) {
    final period = t.hour >= 12 ? 'م' : 'ص';
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  // ================= قوائم الاختيار الذكية =================

  Future<void> _pickUniversity() async {
    String query = '';
    final picked = await showModalBottomSheet<UniversityItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = AppData.universities.where((u) {
              if (query.trim().isEmpty) return true;
              final q = query.trim().toLowerCase();
              return u.name.toLowerCase().contains(q) ||
                  u.code.toLowerCase().contains(q);
            }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.82,
              maxChildSize: 0.94,
              minChildSize: 0.5,
              expand: false,
              builder: (_, scrollCtrl) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF475569),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'اختار جامعتك (31 جامعة)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'ابحث باسم الجامعة أو الاختصار (زي AZU أو CU)...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                        onChanged: (v) => setModalState(() => query = v),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollCtrl,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final uni = filtered[i];
                            final selected = _selectedUniversity == uni.name;
                            return InkWell(
                              onTap: () => Navigator.pop(ctx, uni),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color.fromRGBO(99, 102, 241, 0.2)
                                      : const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFF6366F1)
                                        : const Color(0xFF334155),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: uni.color,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Text(
                                        uni.code,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            uni.name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          if (uni.isAzhar)
                                            const Text(
                                              'تشمل الكليات الشرعية والعربية والعلمية',
                                              style: TextStyle(
                                                color: Color(0xFF10B981),
                                                fontSize: 12,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (selected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: Color(0xFF6366F1),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedUniversity = picked.name;
        final allowed = AppData.getFacultiesFor(picked.name);
        if (_selectedFaculty != null && !allowed.contains(_selectedFaculty)) {
          _selectedFaculty = null;
        }
      });
    }
  }

  Future<void> _pickFaculty() async {
    if (_selectedUniversity == null) {
      _showMsg('اختار جامعتك الأول عشان نظهرلك كلياتها');
      return;
    }
    final faculties = AppData.getFacultiesFor(_selectedUniversity!);
    String query = '';

    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = faculties
                .where((f) => query.trim().isEmpty || f.contains(query.trim()))
                .toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              maxChildSize: 0.92,
              minChildSize: 0.5,
              expand: false,
              builder: (_, scrollCtrl) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF475569),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'كليات $_selectedUniversity',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن كليتك...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                        onChanged: (v) => setModalState(() => query = v),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollCtrl,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final fac = filtered[i];
                            final isAzharFac =
                                AppData.azharOnlyFaculties.contains(fac);
                            final selected = _selectedFaculty == fac;
                            return ListTile(
                              onTap: () => Navigator.pop(ctx, fac),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: selected
                                      ? const Color(0xFF6366F1)
                                      : const Color(0xFF334155),
                                ),
                              ),
                              tileColor: selected
                                  ? const Color.fromRGBO(99, 102, 241, 0.2)
                                  : const Color(0xFF1E293B),
                              leading: Icon(
                                isAzharFac
                                    ? Icons.mosque_rounded
                                    : Icons.account_balance_rounded,
                                color: isAzharFac
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF38BDF8),
                              ),
                              title: Text(
                                fac,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: isAzharFac
                                  ? const Text(
                                      'كلية شرعية / عربية (الأزهر الشريف)',
                                      style: TextStyle(
                                        color: Color(0xFF10B981),
                                        fontSize: 12,
                                      ),
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _selectedFaculty = picked);
    }
  }

  // ================= إضافة مادة =================

  Future<void> _openAddSubjectDialog() async {
    String name = '';
    String difficulty = 'متوسطة';
    int maxAbsences = 4;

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
                    'إضافة مادة جديدة',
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
                      labelText: 'اسم المادة',
                      hintText: 'مثلاً: رياضة 2 أو فقه شافعي أو تشريح',
                    ),
                    onChanged: (v) => name = v,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'مستوى صعوبة المادة:',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppData.difficultyLevels.map((lvl) {
                      return ChoiceChip(
                        label: Text(lvl),
                        selected: difficulty == lvl,
                        selectedColor: const Color(0xFF6366F1),
                        onSelected: (_) =>
                            setModalState(() => difficulty = lvl),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'أقصى عدد غيابات قبل الحرمان:',
                        style:
                            TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: maxAbsences > 1
                                ? () => setModalState(() => maxAbsences--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$maxAbsences',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            onPressed: maxAbsences < 15
                                ? () => setModalState(() => maxAbsences++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      if (name.trim().isEmpty) return;
                      setState(() {
                        _subjects.add(
                          SubjectModel(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            name: name.trim(),
                            difficulty: difficulty,
                            maxAbsences: maxAbsences,
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'إضافة للجدول',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  // ================= إضافة محاضرة =================

  Future<void> _openAddScheduleDialog() async {
    String selectedDay = AppData.weekDays.first;
    String selectedSubject = _subjects.isNotEmpty ? _subjects.first.name : '';
    String customSubject = '';
    String type = 'محاضرة';
    TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 11, minute: 0);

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
                    'إضافة ميعاد لجدول الأسبوع',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'اليوم:',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: AppData.weekDays.map((day) {
                      return ChoiceChip(
                        label: Text(day),
                        selected: selectedDay == day,
                        selectedColor: const Color(0xFF6366F1),
                        onSelected: (_) =>
                            setModalState(() => selectedDay = day),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  if (_subjects.isNotEmpty) ...[
                    const Text(
                      'المادة:',
                      style: TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _subjects.map((sub) {
                        return ChoiceChip(
                          label: Text(sub.name),
                          selected: selectedSubject == sub.name,
                          selectedColor: const Color(0xFF0EA5E9),
                          onSelected: (_) => setModalState(
                              () => selectedSubject = sub.name),
                        );
                      }).toList(),
                    ),
                  ] else
                    TextField(
                      decoration: const InputDecoration(labelText: 'اسم المادة'),
                      onChanged: (v) => customSubject = v,
                    ),
                  const SizedBox(height: 14),
                  const Text(
                    'النوع:',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['محاضرة', 'سكشن', 'معمل'].map((t) {
                      return ChoiceChip(
                        label: Text(t),
                        selected: type == t,
                        selectedColor: const Color(0xFF10B981),
                        onSelected: (_) => setModalState(() => type = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setModalState(() => startTime = picked);
                            }
                          },
                          icon: const Icon(Icons.access_time_rounded, size: 18),
                          label: Text('من: ${_formatTime(startTime)}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: endTime,
                            );
                            if (picked != null) {
                              setModalState(() => endTime = picked);
                            }
                          },
                          icon: const Icon(Icons.access_time_filled, size: 18),
                          label: Text('إلى: ${_formatTime(endTime)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      final subName = _subjects.isNotEmpty
                          ? selectedSubject
                          : customSubject.trim();
                      if (subName.isEmpty) return;
                      setState(() {
                        _schedule.add(
                          ScheduleItem(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            day: selectedDay,
                            subjectName: subName,
                            startTime: _formatTime(startTime),
                            endTime: _formatTime(endTime),
                            type: type,
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'حفظ الميعاد',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  // ================= إضافة مهمة / امتحان =================

  Future<void> _openAddDeadlineDialog() async {
    String title = '';
    String selectedType = AppData.deadlineTypes.first;
    String selectedSubject = _subjects.isNotEmpty ? _subjects.first.name : 'عام';
    DateTime dueDate = DateTime.now().add(const Duration(days: 3));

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
                    'إضافة أسايمنت / امتحان / ديدلاين',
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
                      hintText: 'مثلاً: شيت 3 أو ميدتيرم البرمجة',
                    ),
                    onChanged: (v) => title = v,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'النوع:',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: AppData.deadlineTypes.map((t) {
                      return ChoiceChip(
                        label: Text(t),
                        selected: selectedType == t,
                        selectedColor: const Color(0xFFF59E0B),
                        onSelected: (_) =>
                            setModalState(() => selectedType = t),
                      );
                    }).toList(),
                  ),
                  if (_subjects.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'المادة:',
                      style: TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _subjects.map((sub) {
                        return ChoiceChip(
                          label: Text(sub.name),
                          selected: selectedSubject == sub.name,
                          selectedColor: const Color(0xFF6366F1),
                          onSelected: (_) => setModalState(
                              () => selectedSubject = sub.name),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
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
                    label: Text('تاريخ الديدلاين: ${_formatDate(dueDate)}'),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      if (title.trim().isEmpty) return;
                      setState(() {
                        _deadlines.add(
                          DeadlineItem(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            title: title.trim(),
                            subjectName: selectedSubject,
                            type: selectedType,
                            dueDateIso: dueDate.toIso8601String(),
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'إضافة للجدول',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  // ================= واجهة المراحل الـ 5 =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1120),
        elevation: 0,
        title: Text(
          widget.isEditing ? 'تعديل بياناتك' : 'ظبط بروفايلك في دحيح',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // شريط المراحل العلوي
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Column(
              children: [
                Row(
                  children: List.generate(_stepTitles.length, (i) {
                    final doneOrActive = i <= _step;
                    return Expanded(
                      child: Container(
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: doneOrActive
                              ? const Color(0xFF6366F1)
                              : const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'خطوة ${_step + 1} من ${_stepTitles.length}: ${_stepTitles[_step]}',
                      style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // محتوى الخطوة الحالية
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
              child: _buildStepBody(),
            ),
          ),

          // أزرار التنقل السفلية
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Row(
              children: [
                if (_step > 0) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('رجوع'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _saving
                        ? null
                        : () {
                            if (_step < _stepTitles.length - 1) {
                              if (_validateCurrentStep()) {
                                setState(() => _step++);
                              }
                            } else {
                              _saveEverything();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _step < _stepTitles.length - 1
                                ? 'التالي'
                                : 'احفظ وابني خطتي 🚀',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBody() {
    switch (_step) {
      case 0:
        return _buildStep0BasicInfo();
      case 1:
        return _buildStep1Subjects();
      case 2:
        return _buildStep2Schedule();
      case 3:
        return _buildStep3BudgetCommute();
      default:
        return _buildStep4Deadlines();
    }
  }

  // ---- الخطوة 0: الاسم والجامعة والكلية والتخصص ----
  Widget _buildStep0BasicInfo() {
    final uniObj = _selectedUniversity != null
        ? AppData.findUniversity(_selectedUniversity!)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'عرفنا عليك يا بطل عشان نجهزلك خطتك على مقاسك بالظبط:',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'اسمك إيه؟',
            hintText: 'مثلاً: عبدالله أحمد',
            prefixIcon: Icon(Icons.person_rounded),
          ),
        ),
        const SizedBox(height: 16),

        // اختيار الجامعة
        InkWell(
          onTap: _pickUniversity,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF162032),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Row(
              children: [
                if (uniObj != null)
                  Container(
                    width: 44,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: uniObj.color,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      uniObj.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  )
                else
                  const Icon(Icons.school_rounded, color: Color(0xFF94A3B8)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'جامعتك',
                        style:
                            TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _selectedUniversity ?? 'اضغط لاختيار جامعتك من الـ 31 جامعة',
                        style: TextStyle(
                          color: _selectedUniversity != null
                              ? Colors.white
                              : const Color(0xFF64748B),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // اختيار الكلية
        InkWell(
          onTap: _pickFaculty,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF162032),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_balance_rounded,
                    color: Color(0xFF38BDF8)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'كليتك',
                        style:
                            TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _selectedFaculty ?? 'اضغط لاختيار كليتك',
                        style: TextStyle(
                          color: _selectedFaculty != null
                              ? Colors.white
                              : const Color(0xFF64748B),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // التخصص
        TextField(
          controller: _majorCtrl,
          decoration: const InputDecoration(
            labelText: 'تخصصك (اكتبه بإيدك)',
            hintText: 'مثلاً: هندسة حاسبات / شريعة إسلامية / محاسبة',
            prefixIcon: Icon(Icons.workspace_premium_rounded),
          ),
        ),
      ],
    );
  }

  // ---- الخطوة 1: جدول المواد والصعوبة ----
  Widget _buildStep1Subjects() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'دخل كل مواد الترم ده وصعوبتها عشان دحيح يوزع ساعات المذاكرة بذكاء:',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: _openAddSubjectDialog,
          icon: const Icon(Icons.add_rounded),
          label: const Text('إضافة مادة جديدة'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E293B),
            foregroundColor: const Color(0xFF38BDF8),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFF38BDF8)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_subjects.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'لسه مفيش مواد متضافة.. اضغط على الزرار اللي فوق وضيف موادك 📚',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          )
        else
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 18,
                columns: const [
                  DataColumn(label: Text('المادة')),
                  DataColumn(label: Text('الصعوبة')),
                  DataColumn(label: Text('حد الغياب')),
                  DataColumn(label: Text('حذف')),
                ],
                rows: _subjects.map((sub) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          sub.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(Text(sub.difficulty)),
                      DataCell(Text('${sub.maxAbsences} مرات')),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Color(0xFFEF4444)),
                          onPressed: () =>
                              setState(() => _subjects.remove(sub)),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }

  // ---- الخطوة 2: جدول المحاضرات الأسبوعي ----
  Widget _buildStep2Schedule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'دخل جدول محاضراتك وسكاشنك من السبت للجمعة عشان نربطه بوقت المذاكرة:',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: _openAddScheduleDialog,
          icon: const Icon(Icons.add_alarm_rounded),
          label: const Text('إضافة محاضرة / سكشن للجدول'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E293B),
            foregroundColor: const Color(0xFF38BDF8),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFF38BDF8)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_schedule.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'جدول الأسبوع فاضي لسه.. تقدر تضيف محاضراتك دلوقتي أو تكمل وتضيفها بعدين 🗓️',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          )
        else
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 14,
                columns: const [
                  DataColumn(label: Text('اليوم')),
                  DataColumn(label: Text('المادة')),
                  DataColumn(label: Text('النوع')),
                  DataColumn(label: Text('الوقت')),
                  DataColumn(label: Text('حذف')),
                ],
                rows: _schedule.map((item) {
                  return DataRow(
                    cells: [
                      DataCell(Text(item.day)),
                      DataCell(
                        Text(
                          item.subjectName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(Text(item.type)),
                      DataCell(Text('${item.startTime} - ${item.endTime}')),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Color(0xFFEF4444)),
                          onPressed: () =>
                              setState(() => _schedule.remove(item)),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }

  // ---- الخطوة 3: المواصلات والمصروف ----
  Widget _buildStep3BudgetCommute() {
    final commuteCost = double.tryParse(_commuteCostCtrl.text.trim()) ?? 0;
    final totalBudget = double.tryParse(_budgetCtrl.text.trim()) ?? 0;
    final studyDays = _schedule.map((e) => e.day).toSet().length;
    final daysPerWeek = studyDays > 0 ? studyDays : 5;
    final periodTransport = _budgetType == 'شهري'
        ? commuteCost * daysPerWeek * 4
        : commuteCost * daysPerWeek;
    final netRemaining = (totalBudget - periodTransport).clamp(0, 999999);
    final periodDays = _budgetType == 'شهري' ? 30 : 7;
    final dailyNet = netRemaining / periodDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'خلينا نظبطلك ميزانيتك ووقت المواصلات عشان متتفلسش نص الشهر:',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _commuteHoursCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'بتقعد قد إيه في المواصلات يومياً (رايح + جاي بالساعة)؟',
            hintText: 'مثلاً: 1.5 أو 2',
            prefixIcon: Icon(Icons.directions_bus_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _commuteCostCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'بتصرف كام مواصلات في اليوم (رايح + جاي بالجنيه)؟',
            hintText: 'مثلاً: 35',
            prefixIcon: Icon(Icons.payments_rounded),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'مصروفك بيكون:',
          style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: ['شهري', 'أسبوعي'].map((type) {
            final active = _budgetType == type;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Center(child: Text(type)),
                  selected: active,
                  selectedColor: const Color(0xFF6366F1),
                  onSelected: (_) => setState(() => _budgetType = type),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _budgetCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'قيمة المصروف ال$_budgetType (بالجنيه)',
            hintText: _budgetType == 'شهري' ? 'مثلاً: 2000' : 'مثلاً: 500',
            prefixIcon: const Icon(Icons.account_balance_wallet_rounded),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _sleepHoursCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'ساعات النوم اليومية المتوسطة',
            hintText: 'مثلاً: 7.5',
            prefixIcon: Icon(Icons.bedtime_rounded),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          color: const Color.fromRGBO(16, 185, 129, 0.12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'حسبة دحيح السريعة لمصروفك 💰',
                  style: TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '• المواصلات المتوقعة ($daysPerWeek أيام/أسبوع): ${periodTransport.toStringAsFixed(0)} ج',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  '• صافي المتبقي لأكلك وطلباتك: ${netRemaining.toStringAsFixed(0)} ج',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  '• المتاح ليك يومياً: ${dailyNet.toStringAsFixed(0)} ج / يوم',
                  style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---- الخطوة 4: المهام والامتحانات والديدلاينات ----
  Widget _buildStep4Deadlines() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'دخل الأسايمنتس، الكويزات، البروجكتس، الميدتيرم والفاينل بالديدلاين بتاعهم:',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: _openAddDeadlineDialog,
          icon: const Icon(Icons.assignment_add),
          label: const Text('إضافة مهمة / امتحان / ديدلاين'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E293B),
            foregroundColor: const Color(0xFFF59E0B),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFFF59E0B)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_deadlines.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'مفيش ديدلاينات متضافة حالياً.. تقدر تضيفها دلوقتي أو من جوه التطبيق في أي وقت ✅',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          )
        else
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 14,
                columns: const [
                  DataColumn(label: Text('النوع')),
                  DataColumn(label: Text('المهمة')),
                  DataColumn(label: Text('المادة')),
                  DataColumn(label: Text('الموعد')),
                  DataColumn(label: Text('حذف')),
                ],
                rows: _deadlines.map((d) {
                  return DataRow(
                    cells: [
                      DataCell(Text(d.type)),
                      DataCell(
                        Text(
                          d.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(Text(d.subjectName)),
                      DataCell(Text(_formatDate(d.dueDate))),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Color(0xFFEF4444)),
                          onPressed: () =>
                              setState(() => _deadlines.remove(d)),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }
}