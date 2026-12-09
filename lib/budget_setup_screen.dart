import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'universities_data.dart';
import 'subjects_schedule_screen.dart';
import 'smart_tracking_screen.dart';

class BudgetSetupScreen extends StatefulWidget {
  final String studentName;
  final UniversityModel university;
  final String faculty;
  final String major;
  final List<SubjectItem> subjects;
  final List<LectureSlot> schedule;

  const BudgetSetupScreen({
    super.key,
    required this.studentName,
    required this.university,
    required this.faculty,
    required this.major,
    required this.subjects,
    required this.schedule,
  });

  @override
  State<BudgetSetupScreen> createState() => _BudgetSetupScreenState();
}

class _BudgetSetupScreenState extends State<BudgetSetupScreen> {
  String _budgetPeriod = 'شهري';
  final TextEditingController _totalBudgetController = TextEditingController();
  final TextEditingController _dailyCommuteHoursController = TextEditingController();
  final TextEditingController _dailyCommuteCostController = TextEditingController();
  final TextEditingController _foodController = TextEditingController();
  final TextEditingController _studySuppliesController = TextEditingController();

  // حساب أيام النزول للجامعة في الأسبوع من الجدول
  int get _universityDaysPerWeek {
    final days = widget.schedule.map((s) => s.day).toSet();
    return days.isEmpty ? 4 : days.length;
  }

  double get _totalBudget => double.tryParse(_totalBudgetController.text) ?? 0;
  double get _dailyCommuteHours => double.tryParse(_dailyCommuteHoursController.text) ?? 0;
  double get _dailyCommuteCost => double.tryParse(_dailyCommuteCostController.text) ?? 0;
  double get _food => double.tryParse(_foodController.text) ?? 0;
  double get _supplies => double.tryParse(_studySuppliesController.text) ?? 0;

  // إجمالي تكلفة المواصلات حسب عدد أيام الجامعة في الأسبوع أو الشهر
  double get _calculatedCommuteTotal {
    final multiplier = _budgetPeriod == 'شهري' ? (_universityDaysPerWeek * 4) : _universityDaysPerWeek;
    return _dailyCommuteCost * multiplier;
  }

  // إجمالي ساعات المواصلات في الأسبوع
  double get _weeklyCommuteHours => _dailyCommuteHours * _universityDaysPerWeek;

  double get _totalExpenses => _calculatedCommuteTotal + _food + _supplies;
  double get _remaining => _totalBudget - _totalExpenses;

  int get _daysCount => _budgetPeriod == 'شهري' ? 30 : 7;
  double get _dailyFreeAllowance => _remaining > 0 ? (_remaining / _daysCount) : 0;

  void _finishBudgetSetup() {
    if (_totalBudget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('اكتب إجمالي مصروفك الأول يا ${widget.studentName} عشان نحسبها صح!', style: GoogleFonts.cairo()),
          backgroundColor: Colors.redAccent.shade700,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SmartTrackingScreen(
          studentName: widget.studentName,
          university: widget.university,
          faculty: widget.faculty,
          major: widget.major,
          subjects: widget.subjects,
          schedule: widget.schedule,
          budgetPeriod: _budgetPeriod,
          totalBudget: _totalBudget,
          fixedExpenses: _totalExpenses,
          remainingBudget: _remaining,
          dailyAllowance: _dailyFreeAllowance,
          dailyCommuteHours: _dailyCommuteHours,
          weeklyCommuteHours: _weeklyCommuteHours,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isOverBudget = _totalBudget > 0 && _remaining < 0;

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
          'المواصلات والميزانية',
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
                        value: 0.75,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '3 / 4',
                    style: GoogleFonts.poppins(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                'المواصلات ومصروفك الشخصي 🚌💸',
                style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                'حسبنا إنك بتنزل الجامعة $_universityDaysPerWeek أيام في الأسبوع من جدولك.',
                style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF38BDF8)),
              ),
              const SizedBox(height: 18),

              // قسم المواصلات (وقت + تكلفة رايح وجاي)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withOpacity(0.55),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. مشوار الجامعة (رايح + جاي) ⏱️',
                      style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMoneyField(
                            label: 'ساعات الطريق في اليوم',
                            hint: 'مثلاً: 2.5',
                            icon: Icons.commute_rounded,
                            iconColor: const Color(0xFF38BDF8),
                            controller: _dailyCommuteHoursController,
                            suffix: 'ساعة',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildMoneyField(
                            label: 'تكلفة اليوم (رايح+جاي)',
                            hint: 'مثلاً: 35',
                            icon: Icons.directions_bus_rounded,
                            iconColor: const Color(0xFFF59E0B),
                            controller: _dailyCommuteCostController,
                            suffix: 'ج.م',
                          ),
                        ),
                      ],
                    ),
                    if (_dailyCommuteHours > 0 || _dailyCommuteCost > 0) ...[
                      const SizedBox(height: 10),
                      Text(
                        '📊 بتقضي ${_weeklyCommuteHours.toStringAsFixed(1)} ساعة أسبوعياً في الطريق، وتكلفة مواصلاتك ال$_budgetPeriod: ${_calculatedCommuteTotal.toStringAsFixed(0)} ج.م',
                        style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF6EE7B7)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // اختيار نوع المصروف (شهري / أسبوعي)
              Row(
                children: ['شهري', 'أسبوعي'].map((period) {
                  final isSelected = _budgetPeriod == period;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _budgetPeriod = period),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF38BDF8) : Colors.white12,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'مصروف $period',
                          style: GoogleFonts.cairo(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? const Color(0xFF090D16) : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              _buildMoneyField(
                label: 'إجمالي مصروفك ال$_budgetPeriod (بالجنيه)',
                hint: 'مثلاً: 3000',
                icon: Icons.account_balance_wallet_rounded,
                iconColor: const Color(0xFF10B981),
                controller: _totalBudgetController,
                suffix: 'ج.م',
              ),
              const SizedBox(height: 16),

              _buildMoneyField(
                label: 'الأكل والقهوة في الجامعة (ال$_budgetPeriod)',
                hint: 'فطار، غداء، كافيتريا... (مثلاً: 900)',
                icon: Icons.local_cafe_rounded,
                iconColor: const Color(0xFFF59E0B),
                controller: _foodController,
                suffix: 'ج.م',
              ),
              const SizedBox(height: 16),

              _buildMoneyField(
                label: 'الطباعة والورق ومستلزمات الدراسة',
                hint: 'مذكرات، طباعة مشاريع... (مثلاً: 250)',
                icon: Icons.print_rounded,
                iconColor: const Color(0xFFA855F7),
                controller: _studySuppliesController,
                suffix: 'ج.م',
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isOverBudget
                        ? [Colors.red.shade900.withOpacity(0.4), const Color(0xFF1E293B)]
                        : [const Color(0xFF0F172A), const Color(0xFF1E293B)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isOverBudget ? Colors.redAccent : const Color(0xFF10B981).withOpacity(0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('إجمالي المصاريف الثابتة + المواصلات:', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 13)),
                        Text(
                          '${_totalExpenses.toStringAsFixed(0)} ج.م',
                          style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white12, height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isOverBudget ? 'عجز في الميزانية ⚠️:' : 'المتبقي الحر معاك ✨:',
                          style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          '${_remaining.toStringAsFixed(0)} ج.م',
                          style: GoogleFonts.cairo(
                            color: isOverBudget ? Colors.redAccent : const Color(0xFF10B981),
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                    if (_totalBudget > 0 && !isOverBudget) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '💡 نصيبك اليومي للخروجات والطوارئ: ${_dailyFreeAllowance.toStringAsFixed(0)} جنيه في اليوم',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cairo(color: const Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _finishBudgetSetup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF38BDF8),
                    foregroundColor: const Color(0xFF090D16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'يلا على الديدلاينات والمهام (4 / 4)',
                        style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold),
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

  Widget _buildMoneyField({
    required String label,
    required String hint,
    required IconData icon,
    required Color iconColor,
    required TextEditingController controller,
    required String suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6.0, right: 4.0),
          child: Text(
            label,
            style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.cairo(color: Colors.white38, fontSize: 12),
            prefixIcon: Icon(icon, color: iconColor, size: 20),
            suffixText: suffix,
            suffixStyle: GoogleFonts.cairo(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 12),
            filled: true,
            fillColor: const Color(0xFF1E293B).withOpacity(0.7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.white12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: iconColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}