import 'package:flutter/material.dart';
import 'ai_chat_screen.dart';
import 'app_data.dart';
import 'gpa_screen.dart';
import 'pomodoro_library_screens.dart';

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
          title: 'دحيح AI — المساعد الذكي',
          subtitle: 'اسأله في موادك، لخص محاضراتك، واعمل أسئلة مراجعة بالنت',
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFF6366F1),
          bgColor: const Color(0x296366F1),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  AiChatScreen(profile: profile, subjects: subjects),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _toolCard(
          title: 'غرفة المذاكرة (بومودورو ⏱️)',
          subtitle: 'جلسات تركيز بالساعة مع راحات منتظمة وعداد إنجاز',
          icon: Icons.timer_rounded,
          color: const Color(0xFF0EA5E9),
          bgColor: const Color(0x290EA5E9),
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
          title: 'مكتبة الطالب (السلايدات والكتب 📚)',
          subtitle: 'ارفع محاضراتك وكتبك وملخصاتك متصنفة حسب كل مادة',
          icon: Icons.folder_copy_rounded,
          color: const Color(0xFFF59E0B),
          bgColor: const Color(0x29F59E0B),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => StudentLibraryScreen(subjects: subjects),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _toolCard(
          title: 'حاسبة الـ GPA التراكمي 🎓',
          subtitle:
              'احسب معدل الترم والتراكمي وتقديرك المتوقع بدقة ومن غير أخطاء',
          icon: Icons.calculate_rounded,
          color: const Color(0xFF10B981),
          bgColor: const Color(0x2910B981),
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
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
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
                color: bgColor,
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
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }
}