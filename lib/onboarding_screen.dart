import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';

class OnboardingScreen extends StatefulWidget {
  final bool isEditing;
  final VoidCallback onCompleted;

  const OnboardingScreen({
    super.key,
    this.isEditing = false,
    required this.onCompleted,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _loading = true;
  bool _saving = false;

  final _nameCtrl = TextEditingController();
  final _majorCtrl = TextEditingController();
  final _commuteHoursCtrl = TextEditingController(text: '2');
  final _commuteCostCtrl = TextEditingController(text: '25');
  final _budgetCtrl = TextEditingController(text: '1500');
  final _sleepHoursCtrl = TextEditingController(text: '7');

  String _selectedUniversity = AppData.universities.first.name;
  String _selectedFaculty = AppData.facultiesForUniversity(
    AppData.universities.first.name,
  ).first;
  String _budgetType = 'شهري';
  bool _existingZenqaMode = false;

  List<SubjectModel> _subjects = [];
  List<ScheduleItem> _schedule = [];
  List<DeadlineItem> _deadlines = [];

  @override
  void initState() {
    super.initState();
    _loadExistingIfEditing();
  }

  Future<void> _loadExistingIfEditing() async {
    if (widget.isEditing) {
      final p = await AppStorage.loadProfile();
      final subs = await AppStorage.loadSubjects();
      final sched = await AppStorage.loadSchedule();
      final deads = await AppStorage.loadDeadlines();
      if (p != null) {
        _nameCtrl.text = p.name;
        _selectedUniversity = p.universityName;
        final facs = AppData.facultiesForUniversity(_selectedUniversity);
        _selectedFaculty =
            facs.contains(p.faculty) ? p.faculty : facs.first;
        _majorCtrl.text = p.major;
        _commuteHoursCtrl.text = p.commuteHours.toString();
        _commuteCostCtrl.text = p.commuteCost.toString();
        _budgetType = p.budgetType;
        _budgetCtrl.text = p.totalBudget.toString();
        _sleepHoursCtrl.text = p.sleepHours.toString();
        _existingZenqaMode = p.isZenqaMode;
      }
      _subjects = subs;
      _schedule = sched;
      _deadlines = deads;
    }
    if (!mounted) return;
    setState(() => _loading = false);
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

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickUniversitySheet() async {
    String query = '';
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
            final filtered = AppData.universities.where((u) {
              if (query.trim().isEmpty) return true;
              final q = query.trim().toLowerCase();
              return u.name.toLowerCase().contains(q) ||
                  u.code.toLowerCase().contains(q);
            }).toList();

            return SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.78,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  children: [
                    const Text(
                      'اختار جامعتك 🏛️',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'ابحث باسم الجامعة أو الاختصار (مثلاً: AZU, CU)',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setModalState(() => query = v),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final u = filtered[i];
                          final selected = u.name == _selectedUniversity;
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFF6366F1)
                                    : const Color(0xFF334155),
                              ),
                            ),
                            tileColor: const Color(0xFF1E293B),
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: u.color,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(u.icon, color: Colors.white, size: 18),
                                  Text(
                                    u.code,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            title: Text(
                              u.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              u.isAzhar
                                  ? '${u.code} • تشمل الكليات الشرعية والعربية'
                                  : u.code,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.5,
                              ),
                            ),
                            trailing: selected
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF10B981),
                                  )
                                : null,
                            onTap: () {
                              setState(() {
                                _selectedUniversity = u.name;
                                final facs = AppData.facultiesForUniversity(
                                  _selectedUniversity,
                                );
                                if (!facs.contains(_selectedFaculty)) {
                                  _selectedFaculty = facs.first;
                                }
                              });
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickFacultySheet() async {
    String query = '';
    final allFaculties = AppData.facultiesForUniversity(_selectedUniversity);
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
            final filtered = allFaculties.where((f) {
              if (query.trim().isEmpty) return true;
              return f.contains(query.trim());
            }).toList();

            return SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.72,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  children: [
                    const Text(
                      'اختار كليتك 🎓',
                      style: TextStyle(
                        fontSize: 18,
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
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (_, i) {
                          final fac = filtered[i];
                          final isAzharSpec =
                              AppData.azharOnlyFaculties.contains(fac);
                          final selected = fac == _selectedFaculty;
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFF6366F1)
                                    : const Color(0xFF334155),
                              ),
                            ),
                            tileColor: const Color(0xFF1E293B),
                            title: Text(
                              fac,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: isAzharSpec
                                ? const Text(
                                    'كلية شرعية / عربية (جامعة الأزهر)',
                                    style: TextStyle(
                                      color: Color(0xFF34D399),
                                      fontSize: 11.5,
                                    ),
                                  )
                                : null,
                            trailing: selected
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF10B981),
                                  )
                                : null,
                            onTap: () {
                              setState(() => _selectedFaculty = fac);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addSubjectSheet() async {
    String name = '';
    String difficulty = AppData.difficulties[1];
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
                    'إضافة مادة جديدة 📚',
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
                      hintText: 'مثلاً: رياضة 2 / تشريح / فقه مقارن',
                    ),
                    onChanged: (v) => name = v,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'مدى صعوبة المادة:',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppData.difficulties.map((d) {
                      return ChoiceChip(
                        label: Text(d),
                        selected: difficulty == d,
                        selectedColor: const Color(0xFF6366F1),
                        onSelected: (_) => setModalState(() => difficulty = d),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'أقصى عدد غيابات قبل الحرمان:',
                        style: TextStyle(color: Color(0xFFCBD5E1)),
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
                  const SizedBox(height: 16),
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
                    ),
                    child: const Text(
                      'إضافة للجدول',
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

  String _formatTime(TimeOfDay t) {
    final isPm = t.hour >= 12;
    final h12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final h = h12.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${isPm ? 'م' : 'ص'}';
  }

  Future<void> _addScheduleSheet() async {
    String day = AppData.weekDays.first;
    String subject = _subjects.isNotEmpty ? _subjects.first.name : '';
    String type = AppData.classTypes.first;
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 11, minute: 0);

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
                    'إضافة محاضرة / سكشن للجدول 🗓️',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'اليوم:',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: AppData.weekDays.map((d) {
                      return ChoiceChip(
                        label: Text(d),
                        selected: day == d,
                        selectedColor: const Color(0xFF6366F1),
                        onSelected: (_) => setModalState(() => day = d),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'المادة:',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                  const SizedBox(height: 6),
                  if (_subjects.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _subjects.map((s) {
                        return ChoiceChip(
                          label: Text(s.name),
                          selected: subject == s.name,
                          selectedColor: const Color(0xFF38BDF8),
                          onSelected: (_) =>
                              setModalState(() => subject = s.name),
                        );
                      }).toList(),
                    )
                  else
                    TextField(
                      decoration: const InputDecoration(labelText: 'اسم المادة'),
                      onChanged: (v) => subject = v,
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: AppData.classTypes.map((t) {
                      return ChoiceChip(
                        label: Text(t),
                        selected: type == t,
                        selectedColor: const Color(0xFFF59E0B),
                        onSelected: (_) => setModalState(() => type = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: start,
                            );
                            if (picked != null) {
                              setModalState(() => start = picked);
                            }
                          },
                          icon: const Icon(Icons.access_time_rounded, size: 18),
                          label: Text('من: ${_formatTime(start)}'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: end,
                            );
                            if (picked != null) {
                              setModalState(() => end = picked);
                            }
                          },
                          icon: const Icon(Icons.access_time_filled_rounded,
                              size: 18),
                          label: Text('إلى: ${_formatTime(end)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      if (subject.trim().isEmpty) return;
                      setState(() {
                        _schedule.add(
                          ScheduleItem(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            day: day,
                            subjectName: subject.trim(),
                            type: type,
                            startTime: _formatTime(start),
                            endTime: _formatTime(end),
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'إضافة للجدول',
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

  Future<void> _addDeadlineSheet() async {
    String title = '';
    String type = AppData.deadlineTypes.first;
    String subject = _subjects.isNotEmpty ? _subjects.first.name : 'عام';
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
                    'إضافة مهمة / امتحان / بروجكت 📌',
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
                      hintText: 'مثلاً: ميدتيرم شابتر 1-3 أو شيت 2',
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
                    onPressed: () {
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
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'إضافة للجدول',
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

  Future<void> _nextOrFinish() async {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty) {
        _showError('اكتب اسمك الأول يا بطل!');
        return;
      }
      if (_majorCtrl.text.trim().isEmpty) {
        _showError('اكتب تخصصك أو فرقتك عشان نعرف نظبطلك الخطط!');
        return;
      }
    }

    if (_step == 1 && _subjects.isEmpty) {
      _showError('ضيف مادة واحدة على الأقل عشان نبني جدولك صح!');
      return;
    }

    if (_step < 4) {
      setState(() => _step++);
      return;
    }

    setState(() => _saving = true);
    final profile = StudentProfile(
      name: _nameCtrl.text.trim(),
      universityName: _selectedUniversity,
      faculty: _selectedFaculty,
      major: _majorCtrl.text.trim(),
      commuteHours: double.tryParse(_commuteHoursCtrl.text.trim()) ?? 1.5,
      commuteCost: double.tryParse(_commuteCostCtrl.text.trim()) ?? 20.0,
      budgetType: _budgetType,
      totalBudget: double.tryParse(_budgetCtrl.text.trim()) ?? 1500.0,
      sleepHours: double.tryParse(_sleepHoursCtrl.text.trim()) ?? 7.0,
      isZenqaMode: _existingZenqaMode,
    );

    await AppStorage.saveProfile(profile);
    await AppStorage.saveSubjects(_subjects);
    await AppStorage.saveSchedule(_schedule);
    await AppStorage.saveDeadlines(_deadlines);

    if (!mounted) return;
    setState(() => _saving = false);
    widget.onCompleted();
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        final uni = AppData.findUniversity(_selectedUniversity);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'عرّفنا عليك يا دحيح 👋',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'البيانات دي بتتخزن على موبايلك بس عشان نجهزلك خطة تناسب كليتك بالظبط.',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسمك إيه؟',
                hintText: 'مثلاً: عبدالله',
                prefixIcon: Icon(Icons.person_rounded),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'جامعتك:',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickUniversitySheet,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF162032),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: uni.color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(uni.icon, color: Colors.white, size: 18),
                          Text(
                            uni.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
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
                            uni.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'اضغط للتغيير (31 جامعة مصرية)',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 12,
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
            const Text(
              'كليتك:',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickFacultySheet,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF162032),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.school_rounded, color: Color(0xFF38BDF8)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedFaculty,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _majorCtrl,
              decoration: const InputDecoration(
                labelText: 'تخصصك / القسم / الفرقة (اكتبه بإيدك)',
                hintText: 'مثلاً: هندسة كهرباء - تانية / شريعة - أولى',
                prefixIcon: Icon(Icons.menu_book_rounded),
              ),
            ),
          ],
        );

      case 1:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'جدول موادك وصعوبتها 📚',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addSubjectSheet,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة مادة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_subjects.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'لسه مضفتش مواد.. اضغط "إضافة مادة" فوق عشان تبدأ تعمل جدول موادك.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFF0F172A),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              'المادة',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'الصعوبة',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'حد الغياب',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(width: 36),
                        ],
                      ),
                    ),
                    ..._subjects.map(
                      (s) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Color(0xFF334155)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                s.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                s.difficulty,
                                style:
                                    const TextStyle(color: Color(0xFF38BDF8)),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text('${s.maxAbsences} مرات'),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Color(0xFFEF4444),
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _subjects.remove(s)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );

      case 2:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'جدول الكلية (السبت للجمعة) 🗓️',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addScheduleSheet,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة محاضرة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_schedule.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'ضيف محاضراتك وسكاشنك هنا عشان نربطلك خطة المذاكرة بأيام الكلية (تقدر تكمل وتضيفهم بعدين برضو).',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
              )
            else
              ..._schedule.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(99, 102, 241, 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.day,
                        style: const TextStyle(
                          color: Color(0xFF38BDF8),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      '${item.type}: ${item.subjectName}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${item.startTime} — ${item.endTime}',
                      style: const TextStyle(color: Color(0xFF94A3B8)),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                      ),
                      onPressed: () => setState(() => _schedule.remove(item)),
                    ),
                  ),
                ),
              ),
          ],
        );

      case 3:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'المواصلات والمصروف والنوم 🚌💰',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'عشان نحسبلك صافي المتاح ليومك بعد المواصلات ونظبطلك وقت المذاكرة والراحة.',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _commuteHoursCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'بتقعد كام ساعة في المواصلات يومياً (رايح + جاي)؟',
                hintText: 'مثلاً: 2',
                prefixIcon: Icon(Icons.directions_bus_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _commuteCostCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'تكلفة المواصلات في اليوم (رايح + جاي بالجنيه)',
                hintText: 'مثلاً: 25',
                prefixIcon: Icon(Icons.payments_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _sleepHoursCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'بتنام كام ساعة في اليوم؟',
                hintText: 'مثلاً: 7',
                prefixIcon: Icon(Icons.bedtime_rounded),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'مصروفك بتاخده إزاي؟',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: ['شهري', 'أسبوعي'].map((t) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Center(child: Text(t)),
                      selected: _budgetType == t,
                      selectedColor: const Color(0xFF10B981),
                      onSelected: (_) => setState(() => _budgetType = t),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _budgetCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'إجمالي المصروف الـ $_budgetType (بالجنيه)',
                hintText: _budgetType == 'شهري' ? 'مثلاً: 1500' : 'مثلاً: 400',
                prefixIcon: const Icon(Icons.account_balance_wallet_rounded),
              ),
            ),
          ],
        );

      default:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'المهام والامتحانات والديدلاينات 📌',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addDeadlineSheet,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_deadlines.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'لو عندك كويز، أسايمنت، بروجكت، ميدتيرم أو فاينل ضيفه هنا.. ولو مفيش دلوقتي اضغط "ابدأ رحلتك" تحت وهتقدر تضيفهم في أي وقت!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
              )
            else
              ..._deadlines.map(
                (d) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(
                      Icons.event_note_rounded,
                      color: Color(0xFFF59E0B),
                    ),
                    title: Text(
                      '${d.type}: ${d.title}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${d.subjectName} • ${d.dueDate.day}/${d.dueDate.month}/${d.dueDate.year}',
                      style: const TextStyle(color: Color(0xFF94A3B8)),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                      ),
                      onPressed: () => setState(() => _deadlines.remove(d)),
                    ),
                  ),
                ),
              ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: Text(
          widget.isEditing ? 'تعديل بياناتي وجدولي' : 'تجهيز دحيح (${_step + 1}/5)',
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_step + 1) / 5,
            minHeight: 4,
            backgroundColor: const Color(0xFF1E293B),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6366F1)),
          ),
          Expanded(child: _buildStepContent()),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Row(
              children: [
                if (_step > 0) ...[
                  OutlinedButton(
                    onPressed:
                        _saving ? null : () => setState(() => _step--),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    child: const Text('السابق'),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _nextOrFinish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _step == 4
                          ? const Color(0xFF10B981)
                          : const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _saving
                          ? 'جاري الحفظ...'
                          : _step == 4
                              ? (widget.isEditing
                                  ? 'حفظ التعديلات ✅'
                                  : 'ابدأ رحلتك مع دحيح 🚀')
                              : 'التالي',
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
}