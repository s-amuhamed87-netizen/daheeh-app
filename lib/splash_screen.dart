import 'dart:math';
import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';

class SplashScreen extends StatefulWidget {
  final Widget Function(bool hasProfile) nextScreenBuilder;

  const SplashScreen({
    super.key,
    required this.nextScreenBuilder,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _stage = 0;
  bool _navigated = false;
  late final String _motivation;

  @override
  void initState() {
    super.initState();
    final idx = Random().nextInt(AppData.motivationalPhrases.length);
    _motivation = AppData.motivationalPhrases[idx];
    _runSequence();
  }

  Future<void> _runSequence() async {
    // 1. اللوجو واسم التطبيق والمطور (مدة أطول ومريحة للقراءة)
    await Future<void>.delayed(const Duration(milliseconds: 3800));
    if (!mounted || _navigated) return;
    setState(() => _stage = 1);

    // 2. دعاء الوالدين
    await Future<void>.delayed(const Duration(milliseconds: 3600));
    if (!mounted || _navigated) return;
    setState(() => _stage = 2);

    // 3. صلِّ على النبي ﷺ
    await Future<void>.delayed(const Duration(milliseconds: 2400));
    if (!mounted || _navigated) return;
    setState(() => _stage = 3);

    // 4. دعاء المذاكرة
    await Future<void>.delayed(const Duration(milliseconds: 3400));
    if (!mounted || _navigated) return;
    setState(() => _stage = 4);

    // 5. جملة التحفيز بالعامية المصرية
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    if (!mounted || _navigated) return;
    await _goNext();
  }

  Future<void> _goNext() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    final profile = await AppStorage.loadProfile();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => widget.nextScreenBuilder(profile != null),
      ),
    );
  }

  Widget _buildStageContent() {
    switch (_stage) {
      case 0:
        return Column(
          key: const ValueKey('stage_0'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF0EA5E9)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(99, 102, 241, 0.35),
                    blurRadius: 28,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 62,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'دحيح',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'رفيق الطالب الجامعي في مصر 🇪🇬',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 44),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(30, 41, 59, 0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: const Column(
                children: [
                  Text(
                    'طوره العبد الفقير إلى عفو الله ومرضاته',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'عبدالله بن أحمد بن عبدالله',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      case 1:
        return Padding(
          key: const ValueKey('stage_parents'),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_rounded,
                size: 46,
                color: Color(0xFFF43F5E),
              ),
              const SizedBox(height: 16),
              const Text(
                'دعاء للوالدين 🤲',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFFFDA4AF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color.fromRGBO(244, 63, 94, 0.45),
                  ),
                ),
                child: const Text(
                  'اللهم يا ذا الجلال والإكرام، ابسط على والديَّ من بركاتك ورحمتك ورزقك، واحفظهما من كل سوء ومكروه، وارحمهما كما ربياني صغيرا',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.75,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );

      case 2:
        return Column(
          key: const ValueKey('stage_1'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(16, 185, 129, 0.14),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF10B981)),
              ),
              child: const Icon(
                Icons.mosque_rounded,
                size: 52,
                color: Color(0xFF34D399),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'صلِّ على النبي ﷺ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'اللهم صلِّ وسلم وبارك على سيدنا محمد',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF6EE7B7),
              ),
            ),
          ],
        );

      case 5:
        return Padding(
          key: const ValueKey('stage_2'),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 46,
                color: Color(0xFFF59E0B),
              ),
              const SizedBox(height: 16),
              const Text(
                'دعاء المذاكرة',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFFFBBF24),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color.fromRGBO(245, 158, 11, 0.45),
                  ),
                ),
                child: const Text(
                  'اللهم إنا نسألك فهم النبيين وحفظ المرسلين وملائكتَك المقربين',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.7,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );

      default:
        return Padding(
          key: const ValueKey('stage_3'),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.rocket_launch_rounded,
                size: 54,
                color: Color(0xFF38BDF8),
              ),
              const SizedBox(height: 20),
              Text(
                _motivation,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.6,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B1120), Color(0xFF111C33), Color(0xFF0B1120)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 550),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                  child: _buildStageContent(),
                ),
              ),
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: TextButton(
                    onPressed: _goNext,
                    child: const Text(
                      'تخطي ⏭️',
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 13,
                      ),
                    ),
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