import 'package:flutter/material.dart';
import 'app_data.dart';
import 'app_storage.dart';

class CommuteModeScreen extends StatefulWidget {
  final StudentProfile profile;
  final List<SubjectModel> subjects;

  const CommuteModeScreen({
    super.key,
    required this.profile,
    required this.subjects,
  });

  @override
  State<CommuteModeScreen> createState() => _CommuteModeScreenState();
}

class _CommuteModeScreenState extends State<CommuteModeScreen> {
  List<FlashcardItem> _cards = [];
  int _tasbeehCount = 0;
  int _selectedDhikrIndex = 0;
  int _currentCardIndex = 0;
  bool _showAnswer = false;

  static const List<String> _adhkar = [
    'سبحان الله وبحمده',
    'الحمد لله رب العالمين',
    'لا إله إلا الله وحده لا شريك له',
    'الله أكبر كبيراً',
    'أستغفر الله العظيم وأتوب إليه',
    'اللهم صلِّ وسلم على نبينا محمد ﷺ',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cards = await AppStorage.loadFlashcards();
    final tasbeeh = await AppStorage.loadTasbeeh();
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _tasbeehCount = tasbeeh;
    });
  }

  Future<void> _incrementTasbeeh() async {
    setState(() => _tasbeehCount++);
    await AppStorage.saveTasbeeh(_tasbeehCount);
  }

  Future<void> _resetTasbeeh() async {
    setState(() => _tasbeehCount = 0);
    await AppStorage.saveTasbeeh(0);
  }

  Future<void> _openAddFlashcardDialog() async {
    String question = '';
    String answer = '';
    String subject =
        widget.subjects.isNotEmpty ? widget.subjects.first.name : 'عام';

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
                    'إضافة كارت مراجعة سريع (Flashcard)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (widget.subjects.isNotEmpty) ...[
                    const Text('المادة:',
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
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'السؤال أو المصطلح',
                      hintText: 'مثلاً: إيه هو قانون أوم؟ أو تعريف الفقه؟',
                    ),
                    onChanged: (v) => question = v,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'الإجابة المختصرة',
                      hintText: 'اكتب الإجابة اللي عايز تفتكرها في الطريق...',
                    ),
                    onChanged: (v) => answer = v,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (question.trim().isEmpty || answer.trim().isEmpty) {
                        return;
                      }
                      final newCard = FlashcardItem(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        subjectName: subject,
                        question: question.trim(),
                        answer: answer.trim(),
                      );
                      setState(() {
                        _cards.insert(0, newCard);
                        _currentCardIndex = 0;
                        _showAnswer = false;
                      });
                      await AppStorage.saveFlashcards(_cards);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'حفظ الكارت',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteCurrentCard() async {
    if (_cards.isEmpty) return;
    setState(() {
      _cards.removeAt(_currentCardIndex);
      if (_currentCardIndex >= _cards.length && _cards.isNotEmpty) {
        _currentCardIndex = _cards.length - 1;
      }
      _showAnswer = false;
    });
    await AppStorage.saveFlashcards(_cards);
  }

  List> _buildSmartSuggestions() {
    final mins = (widget.profile.commuteHours * 60).round();
    final hardSub = widget.subjects.isNotEmpty
        ? widget.subjects.first.name
        : 'أصعب مادة عندك';
    return [
      {
        'title': 'اسمع ملخص صوتي أو ريكورد محاضرة ($hardSub)',
        'desc':
            'بدل ما الطريق ياخد منك $mins دقيقة في السكرول، حط السماعة واسمع شرح سريع لأهم نقط المحاضرة.',
      },
      {
        'title': 'راجع 5 كروت Flashcards',
        'desc': 'التكرار المتباعد في المواصلات بيثبّت المعلومات في دماغك أسرع من الحفظ العادي.',
      },
      {
        'title': 'ورد قرآن وأذكار الطريق',
        'desc': '10 دقايق ذكر واستغفار وقراءة صفحة أو اتنين قرآن بتباركلك في يومك ومذاكرتك.',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final mins = (widget.profile.commuteHours * 60).round();
    final suggestions = _buildSmartSuggestions();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // بانر مود المواصلات
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF0284C7)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.directions_bus_filled_rounded,
                  size: 44, color: Colors.white),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مود المواصلات الذكي 🚌',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'مشوارك اليومي ${widget.profile.commuteHours} ساعة ($mins دقيقة) — استغلهم صح بدل تضييع الوقت!',
                      style: const TextStyle(
                        color: Color(0xFFE0F2FE),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // اقتراحات الطريق
        const Text(
          'اقتراحات دحيح لوقت المواصلات',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        ...suggestions.map((item) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.lightbulb_rounded,
                    color: Color(0xFFF59E0B)),
                title: Text(
                  item['title']!,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                subtitle: Text(
                  item['desc']!,
                  style:
                      const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
                ),
              ),
            )),
        const SizedBox(height: 18),

        // بطاقات المراجعة السريعة (Flashcards)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'بطاقات المراجعة السريعة (Flashcards)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextButton.icon(
              onPressed: _openAddFlashcardDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('كارت جديد'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (_cards.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'لسه مفيش كروت مراجعة.. ضيف أهم التعريفات والقوانين عشان تراجعها وإنت راكب!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _openAddFlashcardDialog,
                    icon: const Icon(Icons.style_rounded),
                    label: const Text('أضف أول كارت مراجعة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          InkWell(
            onTap: () => setState(() => _showAnswer = !_showAnswer),
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: _showAnswer
                    ? const Color.fromRGBO(16, 185, 129, 0.14)
                    : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _showAnswer
                      ? const Color(0xFF10B981)
                      : const Color(0xFF6366F1),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(99, 102, 241, 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _cards[_currentCardIndex].subjectName,
                          style: const TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${_currentCardIndex + 1} / ${_cards.length}',
                        style: const TextStyle(
                            color: Color(0xFF94A3B8), fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _showAnswer ? 'الإجابة:' : 'السؤال:',
                    style: TextStyle(
                      color: _showAnswer
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF59E0B),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _showAnswer
                        ? _cards[_currentCardIndex].answer
                        : _cards[_currentCardIndex].question,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _showAnswer
                        ? 'اضغط للرجوع للسؤال'
                        : 'اضغط على الكارت عشان تقلبه وتشوف الإجابة 👆',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: _cards.length > 1
                    ? () => setState(() {
                          _currentCardIndex =
                              (_currentCardIndex - 1 + _cards.length) %
                                  _cards.length;
                          _showAnswer = false;
                        })
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
                label: const Text('السابق'),
              ),
              IconButton(
                onPressed: _deleteCurrentCard,
                icon: const Icon(Icons.delete_outline,
                    color: Color(0xFFEF4444)),
                tooltip: 'حذف الكارت',
              ),
              OutlinedButton.icon(
                onPressed: _cards.length > 1
                    ? () => setState(() {
                          _currentCardIndex =
                              (_currentCardIndex + 1) % _cards.length;
                          _showAnswer = false;
                        })
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
                label: const Text('التالي'),
              ),
            ],
          ),
        ],
        const SizedBox(height: 22),

        // سبحة إلكترونية وأذكار الطريق
        const Text(
          'سبحة الطريق والأذكار 📿',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: List.generate(_adhkar.length, (i) {
                    return ChoiceChip(
                      label: Text(_adhkar[i],
                          style: const TextStyle(fontSize: 12)),
                      selected: _selectedDhikrIndex == i,
                      selectedColor: const Color(0xFF10B981),
                      onSelected: (_) =>
                          setState(() => _selectedDhikrIndex = i),
                    );
                  }),
                ),
                const SizedBox(height: 18),
                InkWell(
                  onTap: _incrementTasbeeh,
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    width: 130,
                    height: 130,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(16, 185, 129, 0.35),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$_tasbeehCount',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'اضغط للتسبيح',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFFD1FAE5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _resetTasbeeh,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('تصفير العداد'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}