import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'universities_data.dart';
import 'budget_setup_screen.dart';

class SubjectItem {
  final String name;
  final String difficulty;
  final Color color;

  SubjectItem({
    required this.name,
    required this.difficulty,
    required this.color,
  });
}

class LectureSlot {
  final String day;
  final String subjectName;
  final String type;
  final String startTime;
  final String endTime;

  LectureSlot({
    required this.day,
    required this.subjectName,
    required this.type,
    required this.startTime,
    required this.endTime,
  });
}

class SubjectsScheduleScreen extends StatefulWidget {
  final String studentName;
  final UniversityModel university;
  final String faculty;
  final String major;

  const SubjectsScheduleScreen({
    super.key,
    required this.studentName,
    required this.university,
    required this.faculty,
    required this.major,
  });

  @override
  State<SubjectsScheduleScreen> createState() => _SubjectsScheduleScreenState();
}

class _SubjectsScheduleScreenState extends State<SubjectsScheduleScreen> {
  final TextEditingController _subjectController = TextEditingController();
  String _selectedDifficulty = 'متوسطة';

  final List<SubjectItem> _subjects = [];
  final List<LectureSlot> _schedule = [];

  final List<String> _weekDays = [
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];
  String _selectedDay = 'السبت';

  Color _getDifficultyColor(String diff) {
    switch (diff) {
      case 'سهلة':
        return const Color(0xFF10B981);
      case 'تقيلة':
        return const Color(0xFFEF4444);
      case 'متوسطة':
      default:
        return const Color(0xFFF59E0B);
    }
  }

  void _addSubject() {
    final name = _subjectController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('اكتب اسم المادة الأول يا بطل!', style: GoogleFonts.cairo()),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    if (_subjects.any((s) => s.name == name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('المادة دي موجودة في قائمتك فعلاً!', style: GoogleFonts.cairo()),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    setState(() {
      _subjects.add(
        SubjectItem(
          name: name,
          difficulty: _selectedDifficulty,
          color: _getDifficultyColor(_selectedDifficulty),
        ),
      );
      _subjectController.text = '';
      _selectedDifficulty = 'متوسطة';
    });
  }

  void _openAddLectureModal() {
    if (_subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ضيف مواد الترم فوق الأول عشان تختار منها في الجدول!', style: GoogleFonts.cairo()),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    String chosenSubject = _subjects.first.name;
    String chosenType = 'محاضرة';
    TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 11, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'إضافة ميعاد ليوم $_selectedDay 📅',
                      style: GoogleFonts.cairo(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text('اختار المادة:', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: chosenSubject,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          style: GoogleFonts.cairo(color: Colors.white, fontSize: 15),
                          items: _subjects.map((sub) {
                            return DropdownMenuItem(value: sub.name, child: Text(sub.name));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setModalState(() => chosenSubject = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('نوع الحصة:', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['محاضرة', 'سكشن', 'معمل'].map((type) {
                        final isSelected = chosenType == type;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setModalState(() => chosenType = type),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF38BDF8) : Colors.white12,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                type,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? const Color(0xFF090D16) : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimeButton(
                            label: 'من الساعة',
                            time: startTime,
                            onTap: () async {
                              final picked = await showTimePicker(context: context, initialTime: startTime);
                              if (picked != null) setModalState(() => startTime = picked);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTimeButton(
                            label: 'إلى الساعة',
                            time: endTime,
                            onTap: () async {
                              final picked = await showTimePicker(context: context, initialTime: endTime);
                              if (picked != null) setModalState(() => endTime = picked);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _schedule.add(
                              LectureSlot(
                                day: _selectedDay,
                                subjectName: chosenSubject,
                                type: chosenType,
                                startTime: startTime.format(context),
                                endTime: endTime.format(context),
                              ),
                            );
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: const Color(0xFF090D16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          'حفظ في الجدول ✓',
                          style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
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

  Widget _buildTimeButton({required String label, required TimeOfDay time, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.cairo(fontSize: 12, color: Colors.white54)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 16, color: Color(0xFF38BDF8)),
                const SizedBox(width: 6),
                Text(
                  time.format(context),
                  textDirection: TextDirection.ltr,
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _continueToNextStep() {
    if (_subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ضيف مادة واحدة على الأقل عشان نقدر نكمل يا ${widget.studentName}!', style: GoogleFonts.cairo()),
          backgroundColor: Colors.redAccent.shade700,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BudgetSetupScreen(
          studentName: widget.studentName,
          university: widget.university,
          faculty: widget.faculty,
          major: widget.major,
          subjects: _subjects,
          schedule: _schedule,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daySlots = _schedule.where((slot) => slot.day == _selectedDay).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'موادك وجدولك الأسبوعي',
          style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: const LinearProgressIndicator(
                        value: 0.50,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '2 / 4',
                    style: GoogleFonts.poppins(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              Text(
                '1. ضيف مواد الترم ده وقيّم صعوبتها 📚',
                style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                'تقييمك للصعوبة هيخلي "دحيح" يوزع ساعات مذاكرتك بذكاء!',
                style: GoogleFonts.cairo(fontSize: 13, color: Colors.white60),
              ),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _subjectController,
                      style: GoogleFonts.cairo(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'اسم المادة (مثلاً: Calculus II أو برمجة)...',
                        hintStyle: GoogleFonts.cairo(color: Colors.white54, fontSize: 14),
                        prefixIcon: const Icon(Icons.menu_book_rounded, color: Color(0xFF38BDF8)),
                        filled: true,
                        fillColor: const Color(0xFF090D16).withOpacity(0.6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('الصعوبة:', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 13)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            children: ['سهلة', 'متوسطة', 'تقيلة'].map((diff) {
                              final isSelected = _selectedDifficulty == diff;
                              final color = _getDifficultyColor(diff);
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _selectedDifficulty = diff),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? color.withOpacity(0.25) : Colors.white.withOpacity(0.04),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected ? color : Colors.white12,
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      diff,
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? color : Colors.white70,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: _addSubject,
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: Text('إضافة المادة للقائمة', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF38BDF8).withOpacity(0.15),
                          foregroundColor: const Color(0xFF38BDF8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Color(0xFF38BDF8)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_subjects.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _subjects.map((sub) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: sub.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sub.color.withOpacity(0.6)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: sub.color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${sub.name} (${sub.difficulty})',
                            style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _subjects.remove(sub);
                                _schedule.removeWhere((slot) => slot.subjectName == sub.name);
                              });
                            },
                            child: const Icon(Icons.close_rounded, size: 16, color: Colors.white60),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 28),
              const Divider(color: Colors.white12),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '2. جدول المحاضرات والسكاشن 🗓️',
                    style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton.icon(
                    onPressed: _openAddLectureModal,
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Color(0xFF10B981)),
                    label: Text(
                      'إضافة ميعاد',
                      style: GoogleFonts.cairo(color: const Color(0xFF10B981), fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _weekDays.length,
                  itemBuilder: (context, index) {
                    final day = _weekDays[index];
                    final isSelected = _selectedDay == day;
                    final hasClasses = _schedule.any((s) => s.day == day);

                    return GestureDetector(
                      onTap: () => setState(() => _selectedDay = day),
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF38BDF8)
                                : (hasClasses ? const Color(0xFF10B981) : Colors.white12),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          children: [
                            Text(
                              day,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? const Color(0xFF090D16) : Colors.white,
                              ),
                            ),
                            if (hasClasses && !isSelected) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              if (daySlots.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.weekend_rounded, color: Colors.white38, size: 36),
                      const SizedBox(height: 8),
                      Text(
                        'يوم $_selectedDay رايق ومفيش محاضرات متسجلة ☕',
                        style: GoogleFonts.cairo(color: Colors.white60, fontSize: 14),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: daySlots.map((slot) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF38BDF8).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              slot.type,
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF38BDF8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  slot.subjectName,
                                  style: GoogleFonts.cairo(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'من ${slot.startTime} إلى ${slot.endTime}',
                                  style: GoogleFonts.cairo(fontSize: 12, color: Colors.white60),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                            onPressed: () => setState(() => _schedule.remove(slot)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _continueToNextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF38BDF8),
                    foregroundColor: const Color(0xFF090D16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'يلا نكمل على الميزانية والمصاريف',
                        style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}