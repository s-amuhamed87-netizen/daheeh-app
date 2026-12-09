import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'student_info_screen.dart';
import 'storage_service.dart';
import 'dashboard_screen.dart';
import 'universities_data.dart';
import 'subjects_schedule_screen.dart';
import 'smart_tracking_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DaheehApp());
}

class DaheehApp extends StatelessWidget {
  const DaheehApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دحيح - شريان الحياة للطالب الجامعي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D16),
        textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFF10B981),
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: const SplashSequenceScreen(),
    );
  }
}

class SplashSequenceScreen extends StatefulWidget {
  const SplashSequenceScreen({super.key});

  @override
  State<SplashSequenceScreen> createState() => _SplashSequenceScreenState();
}

class _SplashSequenceScreenState extends State<SplashSequenceScreen> {
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _startSequence();
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _step = 1);

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _step = 2);

    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;

    final savedData = await StorageService.loadFullProfile();
    if (!mounted) return;

    if (savedData != null) {
      final uniName = savedData['universityName'] ?? '';
      final uni = egyptianUniversities.firstWhere(
        (u) => u.name == uniName,
        orElse: () => egyptianUniversities.last,
      );

      final subjectsList = (savedData['subjects'] as List<dynamic>? ?? []).map((s) {
        return SubjectItem(
          name: s['name'] ?? '',
          difficulty: s['difficulty'] ?? 'متوسطة',
          color: Color(s['color'] ?? 0xFFF59E0B),
        );
      }).toList();

      final scheduleList = (savedData['schedule'] as List<dynamic>? ?? []).map((l) {
        return LectureSlot(
          day: l['day'] ?? 'السبت',
          subjectName: l['subjectName'] ?? '',
          type: l['type'] ?? 'محاضرة',
          startTime: l['startTime'] ?? '9:00 AM',
          endTime: l['endTime'] ?? '11:00 AM',
        );
      }).toList();

      final deadlinesList = (savedData['deadlines'] as List<dynamic>? ?? []).map((d) {
        return TaskDeadlineItem(
          title: d['title'] ?? '',
          subjectName: d['subjectName'] ?? '',
          type: d['type'] ?? 'Assignment',
          deadline: DateTime.tryParse(d['deadline'] ?? '') ?? DateTime.now(),
        );
      }).toList();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DashboardScreen(
            studentName: savedData['studentName'] ?? 'بطل',
            university: uni,
            faculty: savedData['faculty'] ?? '',
            major: savedData['major'] ?? '',
            subjects: subjectsList,
            schedule: scheduleList,
            budgetPeriod: savedData['budgetPeriod'] ?? 'شهري',
            totalBudget: (savedData['totalBudget'] ?? 0).toDouble(),
            fixedExpenses: (savedData['fixedExpenses'] ?? 0).toDouble(),
            remainingBudget: (savedData['remainingBudget'] ?? 0).toDouble(),
            dailyAllowance: (savedData['dailyAllowance'] ?? 0).toDouble(),
            dailyStudyGoalHours: (savedData['dailyStudyGoalHours'] ?? 4.0).toDouble(),
            studyStyle: savedData['studyStyle'] ?? 'بومودورو (25 د + 5 د راحة)',
            dailyCommuteHours: (savedData['dailyCommuteHours'] ?? 0).toDouble(),
            deadlines: deadlinesList,
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const StudentInfoScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.1,
            colors: [Color(0xFF132238), Color(0xFF090D16)],
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 800),
          child: _buildStepContent(),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    if (_step == 0) {
      return Column(
        key: const ValueKey(0),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF10B981)]),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: const Color(0xFF38BDF8).withOpacity(0.35), blurRadius: 30)],
            ),
            child: const Icon(Icons.school_rounded, size: 60, color: Color(0xFF090D16)),
          ),
          const SizedBox(height: 22),
          Text('دَحِّيح', style: GoogleFonts.cairo(fontSize: 42, fontWeight: FontWeight.w900, color: Colors.white)),
          Text('شريان الحياة للطالب الجامعي', style: GoogleFonts.cairo(fontSize: 15, color: const Color(0xFF38BDF8))),
          const SizedBox(height: 45),
          Text(
            'طوّره العبد الفقير إلى عفو الله\nعبدالله بن أحمد بن عبدالله',
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontSize: 14, color: Colors.white70, height: 1.6),
          ),
        ],
      );
    } else if (_step == 1) {
      return Padding(
        key: const ValueKey(1),
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_rounded, color: Color(0xFF10B981), size: 50),
            const SizedBox(height: 18),
            Text(
              'صَلِّ عَلَى النَّبِيِّ ﷺ',
              textAlign: TextAlign.center,
              style: GoogleFonts.amiri(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text('اللهم صلِّ وسلم وبارك على سيدنا محمد', style: GoogleFonts.cairo(fontSize: 15, color: Colors.white60)),
          ],
        ),
      );
    } else {
      return Padding(
        key: const ValueKey(2),
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Color(0xFFF59E0B), size: 46),
            const SizedBox(height: 18),
            Text(
              '«اللَّهُمَّ إِنَّا نَسْأَلُكَ فَهْمَ النَّبِيِّينَ، وَحِفْظَ الْمُرْسَلِينَ، وَالْمَلَائِكَةِ الْمُقَرَّبِينَ»',
              textAlign: TextAlign.center,
              style: GoogleFonts.amiri(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, height: 1.7),
            ),
          ],
        ),
      );
    }
  }
}