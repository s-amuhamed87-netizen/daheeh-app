import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'universities_data.dart';
import 'subjects_schedule_screen.dart';
import 'smart_tracking_screen.dart';
import 'student_library_screen.dart';
import 'ai_tutor_screen.dart';

class DashboardScreen extends StatefulWidget {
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
  final double dailyStudyGoalHours;
  final String studyStyle;
  final double dailyCommuteHours;
  final List<TaskDeadlineItem> deadlines;

  const DashboardScreen({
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
    required this.dailyStudyGoalHours,
    required this.studyStyle,
    required this.dailyCommuteHours,
    required this.deadlines,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTabIndex = 0;
  String? _aiInitialPrompt;

  bool _isEmergencyMode = false;
  final Map<String, int> _absencesCount = {};
  final int _maxAllowedAbsences = 4;

  late double _currentFreeBalance;
  double _spentToday = 0;
  final List<dynamic> _transactions = [];

  int _secondsRemaining = 25 * 60;
  bool _isTimerRunning = false;
  Timer? _timer;
  late String _activeStudySubject;

  @override
  void initState() {
    super.initState();
    _currentFreeBalance = widget.remainingBudget;
    _activeStudySubject = widget.subjects.isNotEmpty ? widget.subjects.first.name : 'مراجعة عامة';
    for (var s in widget.subjects) {
      _absencesCount[s.name] = 0;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _todayArabicName {
    const days = {
      DateTime.saturday: 'السبت',
      DateTime.sunday: 'الأحد',
      DateTime.monday: 'الاثنين',
      DateTime.tuesday: 'الثلاثاء',
      DateTime.wednesday: 'الأربعاء',
      DateTime.thursday: 'الخميس',
      DateTime.friday: 'الجمعة',
    };
    return days[DateTime.now().weekday] ?? 'السبت';
  }

  double _getSubjectWeight(String difficulty) {
    if (_isEmergencyMode) {
      if (difficulty == 'تقيلة') return 3.5;
      if (difficulty == 'متوسطة') return 1.5;
      return 0.5;
    }
    if (difficulty == 'تقيلة') return 2.0;
    if (difficulty == 'متوسطة') return 1.3;
    return 1.0;
  }

  double _calculateRecommendedHours(SubjectItem subject) {
    double totalWeight = 0;
    for (var s in widget.subjects) {
      totalWeight += _getSubjectWeight(s.difficulty);
    }
    if (totalWeight == 0) return 1.0;
    final goal = _isEmergencyMode ? (widget.dailyStudyGoalHours + 2.5) : widget.dailyStudyGoalHours;
    return (_getSubjectWeight(subject.difficulty) / totalWeight) * goal;
  }

  void _openGpaCalculator() {
    final Map<String, double> selectedGrades = {};
    for (var s in widget.subjects) {
      selectedGrades[s.name] = 3.5;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            double totalPoints = 0;
            for (var v in selectedGrades.values) {
              totalPoints += v;
            }
            final gpa = selectedGrades.isEmpty ? 0.0 : (totalPoints / selectedGrades.length);

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('حاسبة الـ GPA التراكمي المتوقع 🎓', style: GoogleFonts.cairo(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF10B981)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('الـ GPA المتوقع للترم:', style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
                          Text(
                            '${gpa.toStringAsFixed(2)} / 4.00',
                            style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFF10B981)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...widget.subjects.map((sub) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(sub.name, style: GoogleFonts.cairo(color: Colors.white, fontSize: 15)),
                            DropdownButton<double>(
                              value: selectedGrades[sub.name],
                              dropdownColor: const Color(0xFF1E293B),
                              style: GoogleFonts.poppins(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold),
                              items: const [
                                DropdownMenuItem(value: 4.0, child: Text('A / A+ (4.0)')),
                                DropdownMenuItem(value: 3.7, child: Text('A- (3.7)')),
                                DropdownMenuItem(value: 3.3, child: Text('B+ (3.3)')),
                                DropdownMenuItem(value: 3.0, child: Text('B (3.0)')),
                                DropdownMenuItem(value: 2.7, child: Text('B- (2.7)')),
                                DropdownMenuItem(value: 2.3, child: Text('C+ (2.3)')),
                                DropdownMenuItem(value: 2.0, child: Text('C (2.0)')),
                                DropdownMenuItem(value: 1.0, child: Text('D (1.0)')),
                              ],
                              onChanged: (val) {
                                if (val != null) setModalState(() => selectedGrades[sub.name] = val);
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAddExpenseModal() {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String category = 'أكل / قهوة';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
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
                    Text('تسجيل مصروف جديد 💸', style: GoogleFonts.cairo(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        hintText: 'المبلغ بالجنيه (مثلاً: 45)',
                        hintStyle: GoogleFonts.cairo(color: Colors.white38, fontSize: 14),
                        prefixIcon: const Icon(Icons.payments_rounded, color: Color(0xFF10B981)),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: ['أكل / قهوة', 'مواصلات', 'طباعة / ورق', 'خروجة / طوارئ'].map((cat) {
                        final isSelected = category == cat;
                        return ChoiceChip(
                          label: Text(cat, style: GoogleFonts.cairo(color: isSelected ? Colors.black : Colors.white)),
                          selected: isSelected,
                          selectedColor: const Color(0xFF38BDF8),
                          backgroundColor: const Color(0xFF1E293B),
                          onSelected: (_) => setModalState(() => category = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: noteController,
                      style: GoogleFonts.cairo(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'ملاحظة اختيارية (مثلاً: قهوة قبل المحاضرة)...',
                        hintStyle: GoogleFonts.cairo(color: Colors.white38, fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final amount = double.tryParse(amountController.text) ?? 0;
                          if (amount <= 0) return;
                          setState(() {
                            _currentFreeBalance -= amount;
                            _spentToday += amount;
                            _transactions.insert(0, {
                              'amount': amount,
                              'category': category,
                              'note': noteController.text.trim().isEmpty ? category : noteController.text.trim(),
                              'time': TimeOfDay.now().format(context),
                            });
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: const Color(0xFF090D16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text('خصم من الرصيد ✓', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold)),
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

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      setState(() => _isTimerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsRemaining > 0) {
          setState(() => _secondsRemaining--);
        } else {
          _timer?.cancel();
          setState(() => _isTimerRunning = false);
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
      _secondsRemaining = 25 * 60;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isEmergencyMode ? const Color(0xFF1A090D) : const Color(0xFF090D16),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTabIndex,
          children: [
            _buildHomeTab(),
            _buildScheduleTab(),
            StudentLibraryScreen(
              subjects: widget.subjects,
              onAskAiAboutFile: (subjectName, fileName) {
                setState(() {
                  _aiInitialPrompt = 'اشرحلي أهم النقاط في ملف "$fileName" الخاص بمادة $subjectName';
                  _selectedTabIndex = 3;
                });
              },
            ),
            AiTutorScreen(
              studentName: widget.studentName,
              faculty: widget.faculty,
              major: widget.major,
              subjects: widget.subjects,
              initialPrompt: _aiInitialPrompt,
            ),
            _buildWalletTab(),
            _buildFocusTab(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0F172A),
        indicatorColor: const Color(0xFF38BDF8).withOpacity(0.2),
        selectedIndex: _selectedTabIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (idx) => setState(() => _selectedTabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined, color: Colors.white60, size: 22),
            selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFF38BDF8), size: 22),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined, color: Colors.white60, size: 22),
            selectedIcon: Icon(Icons.calendar_month_rounded, color: Color(0xFF38BDF8), size: 22),
            label: 'جدولي',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined, color: Colors.white60, size: 22),
            selectedIcon: Icon(Icons.menu_book_rounded, color: Color(0xFFA855F7), size: 22),
            label: 'المكتبة',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined, color: Colors.white60, size: 22),
            selectedIcon: Icon(Icons.auto_awesome_rounded, color: Color(0xFF10B981), size: 22),
            label: 'اسأل AI',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined, color: Colors.white60, size: 22),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF10B981), size: 22),
            label: 'محفظتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined, color: Colors.white60, size: 22),
            selectedIcon: Icon(Icons.timer_rounded, color: Color(0xFFF59E0B), size: 22),
            label: 'الدح',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final todayLectures = widget.schedule.where((s) => s.day == _todayArabicName).toList();
    final bool overDailyLimit = widget.dailyAllowance > 0 && _spentToday > widget.dailyAllowance;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isEmergencyMode
                    ? [Colors.red.shade900, const Color(0xFF1E293B)]
                    : [widget.university.brandColor.withOpacity(0.35), const Color(0xFF1E293B)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _isEmergencyMode ? Colors.redAccent : widget.university.brandColor.withOpacity(0.6)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: widget.university.brandColor, borderRadius: BorderRadius.circular(14)),
                      alignment: Alignment.center,
                      child: Text(
                        widget.university.shortName,
                        textDirection: TextDirection.ltr,
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('أهلاً يا دحيح، ${widget.studentName} 👋', style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('${widget.university.name} • ${widget.faculty}', style: GoogleFonts.cairo(fontSize: 11, color: Colors.white70)),
                          Text('تخصص: ${widget.major}', style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => setState(() => _isEmergencyMode = !_isEmergencyMode),
                        icon: Icon(_isEmergencyMode ? Icons.shield_rounded : Icons.local_fire_department_rounded, size: 18),
                        label: Text(
                          _isEmergencyMode ? 'إلغاء وضع الطوارئ' : '🚨 زنقة الكلاب Mode',
                          style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isEmergencyMode ? Colors.white : Colors.redAccent.shade700,
                          foregroundColor: _isEmergencyMode ? Colors.red.shade900 : Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _openGpaCalculator,
                      icon: const Icon(Icons.calculate_rounded, size: 18),
                      label: Text('GPA', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38BDF8).withOpacity(0.2),
                        foregroundColor: const Color(0xFF38BDF8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFF38BDF8))),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (_isEmergencyMode) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.redAccent),
              ),
              child: Text(
                '🚨 وضع الإنقاذ شغال! تم ضغط الجدول وزيادة التركيز على المواد التقيلة والامتحانات القريبة.',
                style: GoogleFonts.cairo(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'الرصيد الحر المتبقي',
                  value: '${_currentFreeBalance.toStringAsFixed(0)} ج.م',
                  subtitle: overDailyLimit ? '⚠️ عديت الحد اليومي' : 'المتاح يومياً: ${widget.dailyAllowance.toStringAsFixed(0)} ج',
                  color: overDailyLimit ? Colors.redAccent : const Color(0xFF10B981),
                  icon: Icons.account_balance_wallet_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'هدف الدح اليومي',
                  value: '${(_isEmergencyMode ? widget.dailyStudyGoalHours + 2.5 : widget.dailyStudyGoalHours).toStringAsFixed(1)} س',
                  subtitle: '${widget.subjects.length} مواد مسجلة',
                  color: _isEmergencyMode ? Colors.redAccent : const Color(0xFF38BDF8),
                  icon: Icons.auto_awesome_rounded,
                ),
              ),
            ],
          ),

          if (widget.dailyCommuteHours > 0) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.headphones_rounded, color: Color(0xFFF59E0B), size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'وضع المواصلات (${widget.dailyCommuteHours} ساعة يومياً) 🚌',
                          style: GoogleFonts.cairo(color: const Color(0xFFF59E0B), fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        Text(
                          'استغل الطريق في: ورد القرآن والأذكار، أو مراجعة Flashcards مادة $_activeStudySubject!',
                          style: GoogleFonts.cairo(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),

          Text('جدولك النهاردة ($_todayArabicName) 📅', style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          if (todayLectures.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Text(
                'مفيش محاضرات النهاردة! فرصة ذهبية تفرم فيها المواد التقيلة 💪',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(color: Colors.white70, fontSize: 13),
              ),
            )
          else
            ...todayLectures.map((slot) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_rounded, color: Color(0xFF38BDF8)),
                      const SizedBox(width: 12),
                      Expanded(child: Text('${slot.subjectName} (${slot.type})', style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold))),
                      Text('${slot.startTime} - ${slot.endTime}', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 12)),
                    ],
                  ),
                )),

          const SizedBox(height: 22),

          Text('خطة الساعات الذكية وعداد الغياب 🧠', style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          ...widget.subjects.map((sub) {
            final recHours = _calculateRecommendedHours(sub);
            final absences = _absencesCount[sub.name] ?? 0;
            final nearBan = absences >= (_maxAllowedAbsences - 1);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withOpacity(0.75),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: nearBan ? Colors.redAccent : sub.color.withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(width: 8, height: 34, decoration: BoxDecoration(color: sub.color, borderRadius: BorderRadius.circular(6))),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sub.name, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                            Text('الصعوبة: ${sub.difficulty}', style: GoogleFonts.cairo(color: sub.color, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(10)),
                        child: Text('${recHours.toStringAsFixed(1)} س / يوم', style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white10, height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        nearBan ? '⚠️ غياباتك: $absences / $_maxAllowedAbsences (خطر حرمان!)' : 'الغياب المسجل: $absences / $_maxAllowedAbsences',
                        style: GoogleFonts.cairo(color: nearBan ? Colors.redAccent : Colors.white60, fontSize: 12, fontWeight: nearBan ? FontWeight.bold : FontWeight.normal),
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              if (absences > 0) setState(() => _absencesCount[sub.name] = absences - 1);
                            },
                            child: const Icon(Icons.remove_circle_outline, color: Colors.white54, size: 22),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => setState(() => _absencesCount[sub.name] = absences + 1),
                            child: const Icon(Icons.add_circle_outline, color: Colors.redAccent, size: 22),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildScheduleTab() {
    const weekDays = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('جدول الأسبوع والديدلاينات 🗓️', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        if (widget.deadlines.isNotEmpty) ...[
          Text('📌 الديدلاينات والامتحانات القادمة:', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFFF59E0B))),
          const SizedBox(height: 8),
          ...widget.deadlines.map((d) {
            final daysLeft = d.deadline.difference(DateTime.now()).inDays + 1;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${d.title} (${d.subjectName})', style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('باقي $daysLeft يوم', style: GoogleFonts.cairo(color: const Color(0xFFF59E0B), fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
        ...weekDays.map((day) {
          final slots = widget.schedule.where((s) => s.day == day).toList();
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B).withOpacity(0.7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: day == _todayArabicName ? const Color(0xFF38BDF8) : Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day, style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF38BDF8))),
                const SizedBox(height: 6),
                if (slots.isEmpty)
                  Text('يوم رايق مفيش محاضرات ☕', style: GoogleFonts.cairo(color: Colors.white54, fontSize: 13))
                else
                  ...slots.map((s) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('• ${s.subjectName} (${s.type})', style: GoogleFonts.cairo(color: Colors.white, fontSize: 14)),
                            Text('${s.startTime} - ${s.endTime}', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 12)),
                          ],
                        ),
                      )),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWalletTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('محفظة دحيح الذكية 💸', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF065F46), Color(0xFF0F172A)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Column(
              children: [
                Text('الرصيد المتاح للصرف (${widget.budgetPeriod})', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 6),
                Text('${_currentFreeBalance.toStringAsFixed(0)} ج.م', style: GoogleFonts.cairo(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  'صرف النهاردة: ${_spentToday.toStringAsFixed(0)} ج.م / الحد اليومي: ${widget.dailyAllowance.toStringAsFixed(0)} ج.م',
                  style: GoogleFonts.cairo(color: const Color(0xFF6EE7B7), fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _openAddExpenseModal,
              icon: const Icon(Icons.add_circle_rounded),
              label: Text('تسجيل مصروف جديد', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF38BDF8),
                foregroundColor: const Color(0xFF090D16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('سجل مصاريفك الأخيرة:', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          Expanded(
            child: _transactions.isEmpty
                ? Center(child: Text('لسه مسجلتش أي مصاريف إضافية 👍', style: GoogleFonts.cairo(color: Colors.white54)))
                : ListView.builder(
                    itemCount: _transactions.length,
                    itemBuilder: (context, idx) {
                      final tx = _transactions[idx];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.receipt_long_rounded, color: Color(0xFFF59E0B))),
                        title: Text(tx['note'], style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text('${tx['category']} • ${tx['time']}', style: GoogleFonts.cairo(color: Colors.white54, fontSize: 12)),
                        trailing: Text('- ${tx['amount']} ج.م', style: GoogleFonts.cairo(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFocusTab() {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('غرفة المذاكرة (نظام بومودورو) 🔥', style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text('اختار المادة وابدأ الجلسة بدون مشتتات', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 14)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _activeStudySubject,
                isExpanded: true,
                dropdownColor: const Color(0xFF1E293B),
                style: GoogleFonts.cairo(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                items: widget.subjects.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _activeStudySubject = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 36),
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1E293B).withOpacity(0.5),
              border: Border.all(color: _isTimerRunning ? const Color(0xFF10B981) : const Color(0xFF38BDF8), width: 4),
              boxShadow: [BoxShadow(color: (_isTimerRunning ? const Color(0xFF10B981) : const Color(0xFF38BDF8)).withOpacity(0.2), blurRadius: 30)],
            ),
            alignment: Alignment.center,
            child: Text('$minutes:$seconds', style: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(height: 36),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: _toggleTimer,
                icon: Icon(_isTimerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(_isTimerRunning ? 'إيقاف مؤقت' : 'ابدأ الدح دلوقتي', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isTimerRunning ? Colors.orange : const Color(0xFF10B981),
                  foregroundColor: const Color(0xFF090D16),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(onPressed: _resetTimer, icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 28)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(title, style: GoogleFonts.cairo(fontSize: 12, color: Colors.white60)),
          Text(value, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 4),
          Text(subtitle, style: GoogleFonts.cairo(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}