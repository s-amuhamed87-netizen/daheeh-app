import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'universities_data.dart';
import 'subjects_schedule_screen.dart';
import 'dashboard_screen.dart';
import 'storage_service.dart';

class TaskDeadlineItem {
  final String title;
  final String subjectName;
  final String type;
  final DateTime deadline;

  TaskDeadlineItem({
    required this.title,
    required this.subjectName,
    required this.type,
    required this.deadline,
  });
}

class SmartTrackingScreen extends StatefulWidget {
  final String studentName;
  final UniversityModel university;
  final String faculty;
  final String major;
  final List<SubjectItem> subjects;
  final List<LectureSlot> schedule;
  final String budgetPeriod;
  final double totalBudget;
  final double fixedExpenses;
  final double remainingBudget;
  final double dailyAllowance;
  final double dailyCommuteHours;
  final double weeklyCommuteHours;

  const SmartTrackingScreen({
    super.key,
    required this.studentName,
    required this.university,
    required this.faculty,
    required this.major,
    required this.subjects,
    required this.schedule,
    required this.budgetPeriod,
    required this.totalBudget,
    required this.fixedExpenses,
    required this.remainingBudget,
    required this.dailyAllowance,
    required this.dailyCommuteHours,
    required this.weeklyCommuteHours,
  });

  @override
  State<SmartTrackingScreen> createState() => _SmartTrackingScreenState();
}

class _SmartTrackingScreenState extends State<SmartTrackingScreen> {
  double _dailyStudyGoalHours = 4.0;
  double _sleepHours = 7.0;
  String _studyStyle = 'بومودورو (25 د + 5 د راحة)';

  final List<TaskDeadlineItem> _deadlines = [];

  void _openAddDeadlineModal() {
    final titleController = TextEditingController();
    String chosenSubject = widget.subjects.isNotEmpty ? widget.subjects.first.name : 'عام';
    String chosenType = 'Assignment';
    DateTime chosenDate = DateTime.now().add(const Duration(days: 3));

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
                    Text(
                      'إضافة مهمة / امتحان / ديدلاين ⏰',
                      style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleController,
                      style: GoogleFonts.cairo(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'اسم التاسك (مثلاً: شيت 2 أو ميدتيرم الماث)...',
                        hintStyle: GoogleFonts.cairo(color: Colors.white38, fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: ['Assignment', 'Quiz', 'Project', 'Midterm', 'Final'].map((type) {
                        final isSelected = chosenType == type;
                        return ChoiceChip(
                          label: Text(type, style: GoogleFonts.poppins(color: isSelected ? Colors.black : Colors.white, fontSize: 12)),
                          selected: isSelected,
                          selectedColor: const Color(0xFF38BDF8),
                          backgroundColor: const Color(0xFF1E293B),
                          onSelected: (_) => setModalState(() => chosenType = type),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: chosenSubject,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          style: GoogleFonts.cairo(color: Colors.white, fontSize: 14),
                          items: widget.subjects.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))).toList(),
                          onChanged: (val) {
                            if (val != null) setModalState(() => chosenSubject = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: chosenDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 180)),
                        );
                        if (picked != null) setModalState(() => chosenDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('تاريخ التسليم / الامتحان:', style: GoogleFonts.cairo(color: Colors.white70)),
                            Text(
                              '${chosenDate.year}/${chosenDate.month}/${chosenDate.day}',
                              style: GoogleFonts.poppins(color: const Color(0xFF10B981), fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final title = titleController.text.trim();
                          if (title.isEmpty) return;
                          setState(() {
                            _deadlines.add(
                              TaskDeadlineItem(
                                title: title,
                                subjectName: chosenSubject,
                                type: chosenType,
                                deadline: chosenDate,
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
                        child: Text('إضافة للجدول الذكي ✓', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold)),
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

  Future<void> _launchDashboard() async {
    await StorageService.saveFullProfile(
      studentName: widget.studentName,
      university: widget.university,
      faculty: widget.faculty,
      major: widget.major,
      subjects: widget.subjects,
      schedule: widget.schedule,
      budgetPeriod: widget.budgetPeriod,
      totalBudget: widget.totalBudget,
      fixedExpenses: widget.fixedExpenses,
      remainingBudget: widget.remainingBudget,
      dailyAllowance: widget.dailyAllowance,
      dailyStudyGoalHours: _dailyStudyGoalHours,
      studyStyle: _studyStyle,
      dailyCommuteHours: widget.dailyCommuteHours,
      deadlines: _deadlines,
    );

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => DashboardScreen(
          studentName: widget.studentName,
          university: widget.university,
          faculty: widget.faculty,
          major: widget.major,
          subjects: widget.subjects,
          schedule: widget.schedule,
          budgetPeriod: widget.budgetPeriod,
          totalBudget: widget.totalBudget,
          fixedExpenses: widget.fixedExpenses,
          remainingBudget: widget.remainingBudget,
          dailyAllowance: widget.dailyAllowance,
          dailyStudyGoalHours: _dailyStudyGoalHours,
          studyStyle: _studyStyle,
          dailyCommuteHours: widget.dailyCommuteHours,
          deadlines: _deadlines,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'الديدلاينات وخطة التركيز',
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
                        value: 1.0,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '4 / 4',
                    style: GoogleFonts.poppins(color: const Color(0xFF10B981), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الديدلاينات والامتحانات الجاية 📌',
                    style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  TextButton.icon(
                    onPressed: _openAddDeadlineModal,
                    icon: const Icon(Icons.add_alarm_rounded, color: Color(0xFF10B981), size: 18),
                    label: Text('إضافة', style: GoogleFonts.cairo(color: const Color(0xFF10B981), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              Text(
                'ضيف الأسايمنتس، الكويزات، البروجكتس، والميدتيرمات عشان دحيح يرتب أولوياتك.',
                style: GoogleFonts.cairo(fontSize: 12, color: Colors.white60),
              ),
              const SizedBox(height: 12),

              if (_deadlines.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Text(
                    'مفيش ديدلاينات متسجلة لسه (تقدر تضيفها دلوقتي أو من جوه التطبيق)',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(color: Colors.white54, fontSize: 13),
                  ),
                )
              else
                ..._deadlines.map((item) {
                  final daysLeft = item.deadline.difference(DateTime.now()).inDays + 1;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: daysLeft <= 2 ? Colors.redAccent : Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF38BDF8).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(item.type, style: GoogleFonts.poppins(color: const Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
                              Text('${item.subjectName} • باقي $daysLeft يوم', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                          onPressed: () => setState(() => _deadlines.remove(item)),
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 22),

              _buildSliderCard(
                title: 'هدف المذاكرة الصافي في اليوم 📚',
                valueText: '${_dailyStudyGoalHours.toStringAsFixed(1)} ساعة',
                value: _dailyStudyGoalHours,
                min: 1.0,
                max: 10.0,
                divisions: 18,
                activeColor: const Color(0xFF38BDF8),
                onChanged: (val) => setState(() => _dailyStudyGoalHours = val),
              ),
              const SizedBox(height: 14),

              _buildSliderCard(
                title: 'ساعات النوم (مع حساب الصلوات والأكل) 😴',
                valueText: '${_sleepHours.toStringAsFixed(1)} ساعة',
                value: _sleepHours,
                min: 5.0,
                max: 10.0,
                divisions: 10,
                activeColor: const Color(0xFFA855F7),
                onChanged: (val) => setState(() => _sleepHours = val),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _launchDashboard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: const Color(0xFF090D16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 6,
                  ),
                  child: Text(
                    'ولّع الخطة الذكية وافتح دحيح 🚀',
                    style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliderCard({
    required String title,
    required String valueText,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color activeColor,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: activeColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  valueText,
                  style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: activeColor),
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: activeColor,
            inactiveColor: Colors.white12,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}