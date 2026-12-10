import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'app_data.dart';
import 'app_storage.dart';

// ===================================================================
// 1. شاشة تبويب الأدوات الرئيسية (تجمع الـ 4 أدوات)
// ===================================================================

class ToolsHubTab extends StatelessWidget {
  final StudentProfile profile;
  final List<SubjectModel> subjects;

  const ToolsHubTab({
    super.key,
    required this.profile,
    required this.subjects,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        const Text(
          'أدوات الطالب الجامعي 🧰',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'كل اللي محتاجه للمذاكرة والملفات والـ GPA والذكاء الاصطناعي في مكان واحد:',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        ),
        const SizedBox(height: 16),
        _toolCard(
          context: context,
          title: 'دحيح AI — المساعد الذكي',
          subtitle: 'اسأله في موادك، لخص محاضراتك، واعمل أسئلة مراجعة بالنت',
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFF6366F1),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  AiChatScreen(profile: profile, subjects: subjects),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _toolCard(
          context: context,
          title: 'غرفة المذاكرة (بومودورو ⏱️)',
          subtitle: 'جلسات تركيز بالساعة مع راحات منتظمة وعداد إنجاز',
          icon: Icons.timer_rounded,
          color: const Color(0xFF0EA5E9),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PomodoroScreen(
                subjects: subjects,
                isZenqaMode: profile.isZenqaMode,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _toolCard(
          context: context,
          title: 'مكتبة الطالب (السلايدات والكتب 📚)',
          subtitle: 'ارفع محاضراتك وكتبك وملخصاتك متصنفة حسب كل مادة',
          icon: Icons.folder_copy_rounded,
          color: const Color(0xFFF59E0B),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => StudentLibraryScreen(subjects: subjects),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _toolCard(
          context: context,
          title: 'حاسبة الـ GPA التراكمي 🎓',
          subtitle: 'احسب معدل الترم والتراكمي وتقديرك المتوقع بدقة ومن غير أخطاء',
          icon: Icons.calculate_rounded,
          color: const Color(0xFF10B981),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GpaCalculatorScreen(subjects: subjects),
            ),
          ),
        ),
      ],
    );
  }

  Widget _toolCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Color.fromRGBO(
                  (color.r * 255).round(),
                  (color.g * 255).round(),
                  (color.b * 255).round(),
                  0.16,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: Color(0xFF64748B)),
          ],
        ),
      ),
    );
  }
}

// ===================================================================
// 2. غرفة المذاكرة (بومودورو)
// ===================================================================

class PomodoroScreen extends StatefulWidget {
  final List<SubjectModel> subjects;
  final bool isZenqaMode;

  const PomodoroScreen({
    super.key,
    required this.subjects,
    required this.isZenqaMode,
  });

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  int _focusMinutes = 25;
  int _breakMinutes = 5;
  bool _isBreak = false;
  bool _isRunning = false;
  int _remainingSeconds = 25 * 60;
  int _completedSessions = 0;
  String? _selectedSubject;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.isZenqaMode) {
      _focusMinutes = 45;
      _breakMinutes = 5;
      _remainingSeconds = 45 * 60;
    }
    if (widget.subjects.isNotEmpty) {
      _selectedSubject = widget.subjects.first.name;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _applyPreset(int focus, int brk) {
    _timer?.cancel();
    setState(() {
      _focusMinutes = focus;
      _breakMinutes = brk;
      _isBreak = false;
      _isRunning = false;
      _remainingSeconds = focus * 60;
    });
  }

  void _toggleStartPause() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        setState(() {
          _isRunning = false;
          if (!_isBreak) {
            _completedSessions++;
            _isBreak = true;
            _remainingSeconds = _breakMinutes * 60;
          } else {
            _isBreak = false;
            _remainingSeconds = _focusMinutes * 60;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isBreak
                  ? 'عاش يا بطل! خلصت الجلسة، خد راحة $_breakMinutes دقايق ☕'
                  : 'الراحة خلصت.. يلا نرجع نركز في الجلسة اللي بعدها 🚀',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = (_isBreak ? _breakMinutes : _focusMinutes) * 60;
    });
  }

  String _formatClock(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final totalSecs = (_isBreak ? _breakMinutes : _focusMinutes) * 60;
    final progress = totalSecs > 0 ? (1 - (_remainingSeconds / totalSecs)) : 0.0;
    final activeColor =
        _isBreak ? const Color(0xFF10B981) : const Color(0xFF6366F1);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text('غرفة المذاكرة (بومودورو)'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // اختيار النظام
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('كلاسيك (25 / 5)'),
                selected: _focusMinutes == 25,
                selectedColor: const Color(0xFF6366F1),
                onSelected: (_) => _applyPreset(25, 5),
              ),
              ChoiceChip(
                label: const Text('زنقة الكلاب (45 / 5)'),
                selected: _focusMinutes == 45,
                selectedColor: const Color(0xFFDC2626),
                onSelected: (_) => _applyPreset(45, 5),
              ),
              ChoiceChip(
                label: const Text('تركيز عميق (50 / 10)'),
                selected: _focusMinutes == 50,
                selectedColor: const Color(0xFF0EA5E9),
                onSelected: (_) => _applyPreset(50, 10),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // اختيار المادة
          if (widget.subjects.isNotEmpty) ...[
            const Text(
              'بتذاكر مادة إيه دلوقتي؟',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: widget.subjects.map((sub) {
                return ChoiceChip(
                  label: Text(sub.name),
                  selected: _selectedSubject == sub.name,
                  selectedColor: const Color(0xFF38BDF8),
                  onSelected: (_) =>
                      setState(() => _selectedSubject = sub.name),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // الساعة الدائرية
          Center(
            child: SizedBox(
              width: 230,
              height: 230,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    strokeWidth: 12,
                    backgroundColor: const Color(0xFF1E293B),
                    valueColor: AlwaysStoppedAnimation<Color>(activeColor),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isBreak ? 'وقت الراحة ☕' : 'وقت التركيز 🔥',
                          style: TextStyle(
                            color: activeColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatClock(_remainingSeconds),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (_selectedSubject != null)
                          Text(
                            _selectedSubject!,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // أزرار التحكم
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _toggleStartPause,
                icon: Icon(
                    _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(
                  _isRunning ? 'إيقاف مؤقت' : 'ابدأ الجلسة',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة'),
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'عدد الجلسات اللي أنجزتها النهارده:',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                  Text(
                    '$_completedSessions جلسة 🏆',
                    style: const TextStyle(
                      color: Color(0xFFF59E0B),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// 3. مكتبة الطالب (السلايدات والكتب والملخصات)
// ===================================================================

class StudentLibraryScreen extends StatefulWidget {
  final List<SubjectModel> subjects;

  const StudentLibraryScreen({super.key, required this.subjects});

  @override
  State<StudentLibraryScreen> createState() => _StudentLibraryScreenState();
}

class _StudentLibraryScreenState extends State<StudentLibraryScreen> {
  List<LibraryFileItem> _files = [];
  String _filterSubject = 'الكل';

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    final loaded = await AppStorage.loadLibrary();
    if (!mounted) return;
    setState(() => _files = loaded);
  }

  Future<void> _pickAndAddFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);
      if (result == null || result.files.isEmpty) return;
      final picked = result.files.single;
      final path = picked.path;
      if (path == null || path.isEmpty || !mounted) return;

      String title = picked.name;
      String subject =
          widget.subjects.isNotEmpty ? widget.subjects.first.name : 'عام';
      String category = AppData.libraryCategories.first;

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
                      'حفظ الملف في مكتبتك 📚',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      initialValue: title,
                      decoration: const InputDecoration(
                        labelText: 'اسم الملف / المحاضرة',
                      ),
                      onChanged: (v) => title = v,
                    ),
                    const SizedBox(height: 14),
                    if (widget.subjects.isNotEmpty) ...[
                      const Text('تبع مادة إيه؟',
                          style: TextStyle(color: Color(0xFFCBD5E1))),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.subjects.map((s) {
                          return ChoiceChip(
                            label: Text(s.name),
                            selected: subject == s.name,
                            selectedColor: const Color(0xFF6366F1),
                            onSelected: (_) =>
                                setModalState(() => subject = s.name),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                    ],
                    const Text('التصنيف:',
                        style: TextStyle(color: Color(0xFFCBD5E1))),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: AppData.libraryCategories.map((c) {
                        return ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          selectedColor: const Color(0xFFF59E0B),
                          onSelected: (_) =>
                              setModalState(() => category = c),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () async {
                        final item = LibraryFileItem(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          title: title.trim().isEmpty ? picked.name : title.trim(),
                          subjectName: subject,
                          filePath: path,
                          category: category,
                          addedAtIso: DateTime.now().toIso8601String(),
                        );
                        setState(() => _files.insert(0, item));
                        await AppStorage.saveLibrary(_files);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('حفظ في المكتبة',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حصلت مشكلة أثناء اختيار الملف.. جرب تاني'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _openFile(LibraryFileItem item) async {
    final res = await OpenFilex.open(item.filePath);
    if (!mounted) return;
    if (res.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('مش قادر أفتح الملف (${res.message}) — تأكد إنه لسه على الجهاز'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _deleteFile(LibraryFileItem item) async {
    setState(() => _files.remove(item));
    await AppStorage.saveLibrary(_files);
  }

  @override
  Widget build(BuildContext context) {
    final filterOptions = [
      'الكل',
      ...widget.subjects.map((e) => e.name),
    ];
    final filtered = _filterSubject == 'الكل'
        ? _files
        : _files.where((f) => f.subjectName == _filterSubject).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text('مكتبة الطالب 📚'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickAndAddFile,
        backgroundColor: const Color(0xFF6366F1),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('رفع ملف'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: filterOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final sub = filterOptions[i];
                return ChoiceChip(
                  label: Text(sub),
                  selected: _filterSubject == sub,
                  selectedColor: const Color(0xFF6366F1),
                  onSelected: (_) => setState(() => _filterSubject = sub),
                );
              },
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'مكتبتك فاضية لسه.. اضغط على "رفع ملف" تحت عشان تضيف سلايداتك وكتبك وملخصاتك 📂',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 15),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 84),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => _openFile(item),
                          leading: const Icon(Icons.description_rounded,
                              color: Color(0xFFF59E0B), size: 32),
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${item.subjectName} • ${item.category}',
                            style: const TextStyle(
                                color: Color(0xFF94A3B8), fontSize: 12),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Color(0xFFEF4444)),
                            onPressed: () => _deleteFile(item),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// 4. حاسبة الـ GPA التراكمي (مُصلحة 100% ضد أي Dropdown Error)
// ===================================================================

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
          .map((s) => GpaCourse(
                id: s.id,
                name: s.name,
                credits: 3,
                grade: 'A',
              ))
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
        _courses.add(GpaCourse(
          id: '${s.id}_${DateTime.now().microsecondsSinceEpoch}',
          name: s.name,
          credits: 3,
          grade: 'A',
        ));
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
                            const Text('الساعات المعتمدة:',
                                style: TextStyle(color: Color(0xFF94A3B8))),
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
                                    .map((c) => DropdownMenuItem<int>(
                                          value: c,
                                          child: Text('$c ساعات'),
                                        ))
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
                            const Text('التقدير المتوقع:',
                                style: TextStyle(color: Color(0xFF94A3B8))),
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
                                    .map((g) => DropdownMenuItem<String>(
                                          value: g,
                                          child: Text(
                                              '$g (${_gradePoints[g]!.toStringAsFixed(1)})'),
                                        ))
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
                        _courses.add(GpaCourse(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          name: name.trim(),
                          credits: credits,
                          grade: grade,
                        ));
                      });
                      await _saveCourses();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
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
          // كارت النتيجة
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

          // بيانات التراكمي السابق (اختياري)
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
                        fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _prevGpaCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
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
                fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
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
              final safeGrade = _gradePoints.containsKey(course.grade)
                  ? course.grade
                  : 'A';
              final safeCredits = _creditOptions.contains(course.credits)
                  ? course.credits
                  : 3;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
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
                            .map((c) => DropdownMenuItem<int>(
                                  value: c,
                                  child: Text('$c س'),
                                ))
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
                            .map((g) => DropdownMenuItem<String>(
                                  value: g,
                                  child: Text(
                                    g,
                                    style: const TextStyle(
                                      color: Color(0xFF38BDF8),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => course.grade = v);
                          _saveCourses();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Color(0xFFEF4444), size: 20),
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

// ===================================================================
// 5. دحيح AI (المساعد الذكي المربوط بالإنترنت)
// ===================================================================

class AiChatScreen extends StatefulWidget {
  final StudentProfile profile;
  final List<SubjectModel> subjects;

  const AiChatScreen({
    super.key,
    required this.profile,
    required this.subjects,
  });

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List> _messages = [];
  bool _sending = false;
  String _geminiKey = '';

  static const List<String> _quickPrompts = [
    'اشرحلي مفهوم صعب ببساطة',
    'اعملي أسئلة كويز مراجعة',
    'ازاي ألمّ المادة قبل الامتحان؟',
    'لخّصلي خطة مذاكرة سريعة',
  ];

  @override
  void initState() {
    super.initState();
    _loadKey();
    _messages.add({
      'role': 'assistant',
      'text':
          'أهلاً يا ${widget.profile.name} 👋 أنا "دحيح AI" مساعدك الجامعي!\n'
          'عارف إنك في ${widget.profile.faculty} (${widget.profile.universityName}). '
          'اسألني في أي مادة، اطلب شرح أو تلخيص أو أسئلة امتحان، وهساعدك فوراً بالعامية المصرية 🚀',
    });
  }

  Future<void> _loadKey() async {
    final key = await AppStorage.loadAiApiKey();
    if (!mounted) return;
    setState(() => _geminiKey = key);
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _buildSystemPrompt() {
    final subNames = widget.subjects.isEmpty
        ? 'غير محددة'
        : widget.subjects.map((e) => '${e.name} (${e.difficulty})').join('، ');
    return 'أنت "دحيح AI"، مساعد ذكي لطلبة الجامعات في مصر. '
        'تحدث بالعامية المصرية الودودة والواضحة والمنظمة. '
        'بيانات الطالب: الاسم ${widget.profile.name}، الجامعة ${widget.profile.universityName}، '
        'الكلية ${widget.profile.faculty}، التخصص ${widget.profile.major}، '
        'المواد: $subNames. '
        'قدّم إجابات دقيقة ومختصرة وعملية تساعده يفهم ويحل في الامتحان.';
  }

  Future<void> _sendMessage([String? customText]) async {
    final text = (customText ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;

    _inputCtrl.clear();
    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _sending = true;
    });
    _scrollToBottom();

    String reply;
    try {
      if (_geminiKey.isNotEmpty) {
        reply = await _askGemini(text, _geminiKey);
      } else {
        reply = await _askFreeOnlineAi(text);
      }
    } catch (_) {
      reply =
          'معلش يا بطل، الاتصال بالسيرفر وقف لحظة أو النت ضعيف 📶\n'
          'تأكد إن الإنترنت شغال وجرب تبعت سؤالك تاني، أو اضغط على أيقونة الإعدادات ⚙️ فوق وحط مفتاح Gemini مجاني عشان الرد يبقى صاروخ ومن غير أي انتظار!';
    }

    if (!mounted) return;
    setState(() {
      _messages.add({'role': 'assistant', 'text': reply});
      _sending = false;
    });
    _scrollToBottom();
  }

  Future<String> _askGemini(String userText, String apiKey) async {
    final models = ['gemini-2.5-flash', 'gemini-2.0-flash'];
    for (final model in models) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
      );
      final body = jsonEncode({
        'system_instruction': {
          'parts': [
            {'text': _buildSystemPrompt()}
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': userText}
            ],
          }
        ],
      });

      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 25));

      if (res.statusCode == 200) {
        final decoded =
            jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'] as Map<String, dynamic>?;
          final parts = content?['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            final answer = (parts[0]['text'] ?? '').toString().trim();
            if (answer.isNotEmpty) return answer;
          }
        }
      }
    }
    // لو المفتاح فيه مشكلة أو انتهت حصته، نجرب السيرفر المجاني كبديل فوري
    return _askFreeOnlineAi(userText);
  }

  Future<String> _askFreeOnlineAi(String userText) async {
    final uri = Uri.parse('https://text.pollinations.ai/openai');
    final recent = _messages.length > 6
        ? _messages.sublist(_messages.length - 6)
        : _messages;

    final apiMessages = >[
      {'role': 'system', 'content': _buildSystemPrompt()},
      ...recent.map((m) => {
            'role': m['role'] == 'user' ? 'user' : 'assistant',
            'content': m['text'] ?? '',
          }),
    ];

    final res = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'model': 'openai',
            'messages': apiMessages,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (res.statusCode == 200) {
      final raw = utf8.decode(res.bodyBytes).trim();
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final choices = decoded['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final content =
              (choices[0]['message']?['content'] ?? '').toString().trim();
          if (content.isNotEmpty) return content;
        }
      } catch (_) {
        if (raw.isNotEmpty) return raw;
      }
    }

    // محاولة بديلة مباشرة
    final fallbackUri = Uri.parse('https://text.pollinations.ai/');
    final fallbackRes = await http
        .post(
          fallbackUri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'messages': [
              {'role': 'system', 'content': _buildSystemPrompt()},
              {'role': 'user', 'content': userText},
            ],
            'model': 'openai',
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (fallbackRes.statusCode == 200) {
      final text = utf8.decode(fallbackRes.bodyBytes).trim();
      if (text.isNotEmpty) return text;
    }

    throw Exception('AI server unreachable');
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openApiKeySettings() async {
    final ctrl = TextEditingController(text: _geminiKey);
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
                'إعدادات محرك الذكاء الاصطناعي ⚙️',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'دحيح AI شغال مجاناً من غير مفتاح. لكن لو عايز سرعة أعلى وقدرات Gemini الرسمية، تقدر تجيب مفتاح مجاني من aistudio.google.com وتحطه هنا:',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  labelText: 'Gemini API Key (اختياري)',
                  hintText: 'AIzaSy...',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final val = ctrl.text.trim();
                  await AppStorage.saveAiApiKey(val);
                  if (!mounted) return;
                  setState(() => _geminiKey = val);
                  if (ctx.mounted) Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        val.isEmpty
                            ? 'تم التبديل للوضع المجاني التلقائي ✅'
                            : 'تم حفظ مفتاح Gemini بنجاح 🚀',
                      ),
                      backgroundColor: const Color(0xFF059669),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('حفظ الإعدادات',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: Column(
          children: [
            const Text('دحيح AI ✨',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text(
              _geminiKey.isNotEmpty ? 'Gemini Turbo متصل' : 'متصل أونلاين (مجاني)',
              style: const TextStyle(color: Color(0xFF10B981), fontSize: 11),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'إعدادات مفتاح Gemini',
            icon: const Icon(Icons.settings_rounded),
            onPressed: _openApiKeySettings,
          ),
        ],
      ),
      body: Column(
        children: [
          // اقتراحات أسئلة سريعة
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _quickPrompts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                return ActionChip(
                  label: Text(_quickPrompts[i],
                      style: const TextStyle(fontSize: 12)),
                  onPressed: _sending
                      ? null
                      : () => _sendMessage(_quickPrompts[i]),
                );
              },
            ),
          ),

          // قائمة الرسائل
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (_, i) {
                if (_sending && i == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'دحيح بيفكر ويكتبلك الإجابة...',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = _messages[i];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.82,
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF6366F1)
                          : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: isUser
                          ? null
                          : Border.all(color: const Color(0xFF334155)),
                    ),
                    child: SelectableText(
                      msg['text'] ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        height: 1.55,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // شريط الكتابة
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: 'اسأل دحيح AI في أي مادة...',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : () => _sendMessage(),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}