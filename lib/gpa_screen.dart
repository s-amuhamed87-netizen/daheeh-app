import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';

class GpaCalculatorScreen extends StatefulWidget {
  final List<SubjectModel> subjects;

  const GpaCalculatorScreen({super.key, required this.subjects});

  @override
  State<GpaCalculatorScreen> createState() => _GpaCalculatorScreenState();
}

class _GpaCalculatorScreenState extends State<GpaCalculatorScreen> {
  static const Map<String, double> _gradePoints = {
    'A+': 4.0,
    'A': 4.0,
    'A-': 3.7,
    'B+': 3.3,
    'B': 3.0,
    'B-': 2.7,
    'C+': 2.3,
    'C': 2.0,
    'C-': 1.7,
    'D+': 1.3,
    'D': 1.0,
    'F': 0.0,
  };

  static const List<int> _creditOptions = [1, 2, 3, 4, 5, 6];

  List<GpaCourse> _courses = [];
  final _prevGpaCtrl = TextEditingController();
  final _prevCreditsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _prevGpaCtrl.dispose();
    _prevCreditsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    final saved = await AppStorage.loadGpaCourses();
    if (!mounted) return;
    if (saved.isEmpty && widget.subjects.isNotEmpty) {
      final imported = widget.subjects
          .map(
            (s) => GpaCourse(
              id: s.id,
              name: s.name,
              credits: 3,
              grade: 'A',
            ),
          )
          .toList();
      setState(() => _courses = imported);
      await AppStorage.saveGpaCourses(imported);
    } else {
      setState(() => _courses = saved);
    }
  }

  Future<void> _saveCourses() async {
    await AppStorage.saveGpaCourses(_courses);
  }

  Future<void> _importFromSubjects() async {
    if (widget.subjects.isEmpty) return;
    final existingNames = _courses.map((c) => c.name).toSet();
    bool addedAny = false;
    for (final s in widget.subjects) {
      if (!existingNames.contains(s.name)) {
        _courses.add(
          GpaCourse(
            id: '${s.id}_${DateTime.now().microsecondsSinceEpoch}',
            name: s.name,
            credits: 3,
            grade: 'A',
          ),
        );
        addedAny = true;
      }
    }
    if (addedAny) {
      setState(() {});
      await _saveCourses();
    }
  }

  Future<void> _addCourseDialog() async {
    String name = '';
    int credits = 3;
    String grade = 'A';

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
                    'إضافة مادة لحسبة الـ GPA',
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
                      hintText: 'مثلاً: دوائر كهربائية',
                    ),
                    onChanged: (v) => name = v,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'الساعات المعتمدة:',
                              style: TextStyle(color: Color(0xFF94A3B8)),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF162032),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFF334155)),
                              ),
                              child: DropdownButton<int>(
                                value: credits,
                                isExpanded: true,
                                underline: const SizedBox.shrink(),
                                dropdownColor: const Color(0xFF1E293B),
                                items: _creditOptions
                                    .map(
                                      (c) => DropdownMenuItem<int>(
                                        value: c,
                                        child: Text('$c ساعات'),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setModalState(() => credits = v);
                                  }
                                },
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
                            const Text(
                              'التقدير المتوقع:',
                              style: TextStyle(color: Color(0xFF94A3B8)),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF162032),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFF334155)),
                              ),
                              child: DropdownButton<String>(
                                value: grade,
                                isExpanded: true,
                                underline: const SizedBox.shrink(),
                                dropdownColor: const Color(0xFF1E293B),
                                items: _gradePoints.keys
                                    .map(
                                      (g) => DropdownMenuItem<String>(
                                        value: g,
                                        child: Text(
                                          '$g (${_gradePoints[g]!.toStringAsFixed(1)})',
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setModalState(() => grade = v);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () async {
                      if (name.trim().isEmpty) return;
                      setState(() {
                        _courses.add(
                          GpaCourse(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            name: name.trim(),
                            credits: credits,
                            grade: grade,
                          ),
                        );
                      });
                      await _saveCourses();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'إضافة',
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

  String _arabicRating(double gpa) {
    if (gpa >= 3.7) return 'امتياز مع مرتبة الشرف 🏆';
    if (gpa >= 3.4) return 'امتياز 🌟';
    if (gpa >= 2.8) return 'جيد جداً 🔥';
    if (gpa >= 2.2) return 'جيد 👍';
    if (gpa >= 2.0) return 'مقبول ⚠️';
    return 'شد حيلك.. محتاج ترفع التقدير 🚨';
  }

  @override
  Widget build(BuildContext context) {
    double termPoints = 0;
    int termCredits = 0;
    for (final c in _courses) {
      final pts = _gradePoints[c.grade] ?? 0.0;
      termPoints += pts * c.credits;
      termCredits += c.credits;
    }
    final termGpa = termCredits > 0 ? termPoints / termCredits : 0.0;

    final prevGpa = double.tryParse(_prevGpaCtrl.text.trim()) ?? 0.0;
    final prevCredits = int.tryParse(_prevCreditsCtrl.text.trim()) ?? 0;
    final totalCredits = termCredits + prevCredits;
    final cumulativeGpa = totalCredits > 0
        ? ((prevGpa * prevCredits) + termPoints) / totalCredits
        : termGpa;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text('حاسبة الـ GPA التراكمي 🎓'),
        centerTitle: true,
        actions: [
          if (widget.subjects.isNotEmpty)
            IconButton(
              tooltip: 'استيراد موادك الحالية',
              icon: const Icon(Icons.download_done_rounded),
              onPressed: _importFromSubjects,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCourseDialog,
        backgroundColor: const Color(0xFF10B981),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة مادة'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 86),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF059669), Color(0xFF0284C7)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  'الـ GPA التراكمي المتوقع',
                  style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  cumulativeGpa.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 46,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  _arabicRating(cumulativeGpa),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'معدل الترم الحالي: ${termGpa.toStringAsFixed(2)}  •  ساعات الترم: $termCredits  •  إجمالي الساعات: $totalCredits',
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(color: Color(0xFFE0F2FE), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'التراكمي السابق (اختياري — لو مش أول ترم ليك):',
                    style: TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _prevGpaCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'الـ GPA السابق',
                            hintText: 'مثلاً 3.2',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _prevCreditsCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'الساعات السابقة',
                            hintText: 'مثلاً 36',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'مواد الترم الحالي:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          if (_courses.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'مفيش مواد في الحاسبة لسه.. اضغط على "إضافة مادة" تحت',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
            )
          else
            ..._courses.map((course) {
              final safeGrade =
                  _gradePoints.containsKey(course.grade) ? course.grade : 'A';
              final safeCredits = _creditOptions.contains(course.credits)
                  ? course.credits
                  : 3;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          course.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: safeCredits,
                        underline: const SizedBox.shrink(),
                        dropdownColor: const Color(0xFF1E293B),
                        items: _creditOptions
                            .map(
                              (c) => DropdownMenuItem<int>(
                                value: c,
                                child: Text('$c س'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => course.credits = v);
                          _saveCourses();
                        },
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: safeGrade,
                        underline: const SizedBox.shrink(),
                        dropdownColor: const Color(0xFF1E293B),
                        items: _gradePoints.keys
                            .map(
                              (g) => DropdownMenuItem<String>(
                                value: g,
                                child: Text(
                                  g,
                                  style: const TextStyle(
                                    color: Color(0xFF38BDF8),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => course.grade = v);
                          _saveCourses();
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Color(0xFFEF4444),
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() => _courses.remove(course));
                          _saveCourses();
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}