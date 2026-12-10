import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'app_data.dart';
import 'app_storage.dart';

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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _toggleStartPause,
                icon: Icon(
                  _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(
                  _isRunning ? 'إيقاف مؤقت' : 'ابدأ الجلسة',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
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
                      const Text(
                        'تبع مادة إيه؟',
                        style: TextStyle(color: Color(0xFFCBD5E1)),
                      ),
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
                    const Text(
                      'التصنيف:',
                      style: TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: AppData.libraryCategories.map((c) {
                        return ChoiceChip(
                          label: Text(c),
                          selected: category == c,
                          selectedColor: const Color(0xFFF59E0B),
                          onSelected: (_) => setModalState(() => category = c),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () async {
                        final item = LibraryFileItem(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          title:
                              title.trim().isEmpty ? picked.name : title.trim(),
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
                      child: const Text(
                        'حفظ في المكتبة',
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
          content: Text(
            'مش قادر أفتح الملف (${res.message}) — تأكد إنه لسه على الجهاز',
          ),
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
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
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
                    itemBuilder: (context, i) {
                      final item = filtered[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => _openFile(item),
                          leading: const Icon(
                            Icons.description_rounded,
                            color: Color(0xFFF59E0B),
                            size: 32,
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${item.subjectName} • ${item.category}',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Color(0xFFEF4444),
                            ),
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