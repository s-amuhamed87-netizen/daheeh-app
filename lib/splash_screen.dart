import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';

class SplashScreen extends StatefulWidget {
  final void Function(StudentProfile? profile) onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _stage = 0;
  bool _completed = false;
  Timer? _timer;
  StudentProfile? _loadedProfile;
  late final String _motivationQuote;

  static const List<String> _egyptianMotivations = [
    'يلا يا دحيح.. الكلية مش هتخلص لوحدها، هنلمّ الليلة ونقفل الترم على نضيف! 🚀',
    'كوباية الشاي أو القهوة في إيدك.. النهارده يوم الإنجاز والامتياز يا بطل ☕🔥',
    'سيب التليفون اللي بيسرق وقتك.. وتعالى ننجز اللي ورانا ونكسب اليوم 💪',
    'اللي ذاكر ذاكر؟ لأ، مع دحيح لسه بدري وهنجيبها امتياز بإذن الله ✨',
    'شد حيلك يا بطل.. تعب النهارده هو اللي هيخليك ترفع راسك يوم النتيجة 🎓',
  ];

  @override
  void initState() {
    super.initState();
    _motivationQuote =
        _egyptianMotivations[Random().nextInt(_egyptianMotivations.length)];
    _preloadProfile();
    _runSequence();
  }

  Future<void> _preloadProfile() async {
    _loadedProfile = await AppStorage.loadProfile();
  }

  void _runSequence() {
    // المرحلة 0: اللوجو + دحيح + اسم المطور (مدة طويلة 4.5 ثانية)
    _timer = Timer(const Duration(milliseconds: 4500), () {
      if (!mounted) return;
      setState(() => _stage = 1);

      // المرحلة 1: صلِّ على النبي ﷺ (2.5 ثانية)
      _timer = Timer(const Duration(milliseconds: 2500), () {
        if (!mounted) return;
        setState(() => _stage = 2);

        // المرحلة 2: دعاء المذاكرة (3.5 ثانية)
        _timer = Timer(const Duration(milliseconds: 3500), () {
          if (!mounted) return;
          setState(() => _stage = 3);

          // المرحلة 3: جملة التحفيز المصرية (3.5 ثانية ثم دخول تلقائي)
          _timer = Timer(const Duration(milliseconds: 3500), () {
            _finishSplash();
          });
        });
      });
    });
  }

  Future<void> _finishSplash() async {
    if (_completed || !mounted) return;
    _completed = true;
    _timer?.cancel();
    _loadedProfile ??= await AppStorage.loadProfile();
    if (!mounted) return;
    widget.onFinished(_loadedProfile);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFF0B1120),
              Color(0xFF131C31),
              Color(0xFF0F172A),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                // شريط التقدم العلوي + زرار تخطي خفيف بعد شاشة المطور
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(4, (i) {
                        final active = i == _stage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(left: 6),
                          width: active ? 26 : 8,
                          height: 6,
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xFF6366F1)
                                : const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        );
                      }),
                    ),
                    if (_stage >= 1)
                      TextButton(
                        onPressed: _finishSplash,
                        child: const Text(
                          'تخطي',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 14,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 48),
                  ],
                ),

                // محتوى المرحلة الحالية مع أنيميشن ناعم
                Expanded(
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 650),
                      transitionBuilder: (child, anim) {
                        return FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.94, end: 1.0)
                                .animate(anim),
                            child: child,
                          ),
                        );
                      },
                      child: _buildCurrentStage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStage() {
    switch (_stage) {
      case 0:
        return _buildLogoAndDevStage();
      case 1:
        return _buildSalawatStage();
      case 2:
        return _buildDuaStage();
      default:
        return _buildMotivationStage();
    }
  }

  Widget _buildLogoAndDevStage() {
    return Column(
      key: const ValueKey('stage_0'),
      mainAxisSize: MainAxisSize.min,
      children: [
        // مكان اللوجو الخاص بك (لاحقاً نستبدل الأيقونة بصورتك)
        Container(
          width: 116,
          height: 116,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF38BDF8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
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
        const SizedBox(height: 24),
        const Text(
          'دحيح',
          style: TextStyle(
            fontSize: 44,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'رفيقك الذكي في الحياة الجامعية',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF38BDF8),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 52),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(30, 41, 59, 0.85),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color.fromRGBO(99, 102, 241, 0.35),
            ),
          ),
          child: const Column(
            children: [
              Text(
                'طوره العبد الفقير إلى عفو الله ومرضاته',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFFCBD5E1),
                  height: 1.5,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'عبدالله بن أحمد بن عبدالله',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSalawatStage() {
    return Column(
      key: const ValueKey('stage_1'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: const Color.fromRGBO(16, 185, 129, 0.14),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color.fromRGBO(16, 185, 129, 0.5),
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            size: 46,
            color: Color(0xFF10B981),
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'صلِّ على النبي ﷺ',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'اللهم صلِّ وسلم وبارك على سيدنا محمد',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget _buildDuaStage() {
    return Container(
      key: const ValueKey('stage_2'),
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(30, 41, 59, 0.78),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: const Color.fromRGBO(245, 158, 11, 0.4),
        ),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 50,
            color: Color(0xFFF59E0B),
          ),
          SizedBox(height: 16),
          Text(
            'دعاء المذاكرة',
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFFF59E0B),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'اللهم إنا نسألك فهم النبيين وحفظ المرسلين وملائكتَك المقربين',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.75,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationStage() {
    return Column(
      key: const ValueKey('stage_3'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: const Color.fromRGBO(99, 102, 241, 0.16),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color.fromRGBO(99, 102, 241, 0.55),
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.rocket_launch_rounded,
            size: 46,
            color: Color(0xFF38BDF8),
          ),
        ),
        const SizedBox(height: 26),
        Text(
          _motivationQuote,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.65,
          ),
        ),
        const SizedBox(height: 34),
        ElevatedButton.icon(
          onPressed: _finishSplash,
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text(
            'يلا نبدأ',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}