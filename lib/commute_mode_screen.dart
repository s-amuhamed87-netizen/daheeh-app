import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  int _section = 0; // 0: خطة الطريق, 1: Flashcards, 2: سبحة الأذكار

  List<FlashcardItem> _cards = [];
  String _filterSubject = 'الكل';
  int _cardIndex = 0;
  bool _showAnswer = false;

  int _zikrIndex = 0;
  int _sessionTasbeeh = 0;
  int _totalTasbeeh = 0;

  final List<bool> _tripTasksDone = [false, false, false];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cards = await AppStorage.loadFlashcards();
    final tasbeeh = await AppStorage.loadTasbeehCount();
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _totalTasbeeh = tasbeeh;
    });
  }

  String _hardestSubjectName() {
    for (final s in widget.subjects) {
      if (s.difficulty.contains('نار')) return s.name;
    }
    for (final s in widget.subjects) {
      if (s.difficulty == 'صعبة') return s.name;
    }
    if (widget.subjects.isNotEmpty) return widget.subjects.first.name;
    return 'أهم مادة عندك';
  }

  Future<void> _incrementTasbeeh() async {
    HapticFeedback.lightImpact();
    setState(() {
      _sessionTasbeeh++;
      _totalTasbeeh++;
    });
    await AppStorage.saveTasbeehCount(_totalTasbeeh);
  }

  Future<void> _resetTotalTasbeeh() async {
    setState(() {
      _sessionTasbeeh = 0;
      _totalTasbeeh = 0;
    });
    await AppStorage.saveTasbeehCount(0);
  }

  Future<void> _openAddFlashcardSheet() async {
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
                    'إضافة بطاقة مراجعة (Flashcard) 🧠',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (widget.subjects.isNotEmpty) ...[
                    const Text(
                      'المادة:',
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
                  TextField(
                    autofocus: true,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'السؤال / المصطلح / القانون',
                      hintText: 'مثلاً: إيه الفرق بين الـ Stack والـ Queue؟',
                    ),
                    onChanged: (v) => question = v,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'الإجابة / الملخص السريع',
                      hintText: 'اكتب الإجابة المختصرة عشان تفتكرها في الطريق',
                    ),
                    onChanged: (v) => answer = v,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (question.trim().isEmpty || answer.trim().isEmpty) {
                        return;
                      }
                      final item = FlashcardItem(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        subjectName: subject,
                        question: question.trim(),
                        answer: answer.trim(),
                      );
                      setState(() {
                        _cards.insert(0, item);
                        _cardIndex = 0;
                        _showAnswer = false;
                      });
                      await AppStorage.saveFlashcards(_cards);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'حفظ البطاقة',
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
  }

  Future<void> _deleteFlashcard(FlashcardItem card) async {
    setState(() {
      _cards.remove(card);
      _showAnswer = false;
      if (_cardIndex > 0) _cardIndex--;
    });
    await AppStorage.saveFlashcards(_cards);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _buildHeaderCard(),
        const SizedBox(height: 14),
        Row(
          children: [
            _sectionButton(0, 'خطة الطريق', Icons.route_rounded),
            const SizedBox(width: 8),
            _sectionButton(1, 'Flashcards', Icons.style_rounded),
            const SizedBox(width: 8),
            _sectionButton(2, 'سبحة وأذكار', Icons.mosque_rounded),
          ],
        ),
        const SizedBox(height: 16),
        if (_section == 0) _buildTripPlanSection(),
        if (_section == 1) _buildFlashcardsSection(),
        if (_section == 2) _buildTasbeehSection(),
      ],
    );
  }

  Widget _buildHeaderCard() {
    final int totalMinutes = (widget.profile.commuteHours * 60).round();
    final int safeMinutes = totalMinutes > 0 ? totalMinutes : 60;
    final int oneWay = (safeMinutes / 2).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF0E7490)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مود المواصلات 🚌🎧',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'بتقضي $safeMinutes دقيقة في اليوم (حوالي $oneWay د رايح + $oneWay د جاي) — خلينا نستغلهم صح بدل السكرول!',
                  style: const TextStyle(
                    color: Color(0xFFE0F2FE),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionButton(int index, String label, IconData icon) {
    final bool active = _section == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _section = index),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF6366F1) : const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? const Color(0xFF818CF8) : const Color(0xFF334155),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: active ? Colors.white : const Color(0xFF94A3B8),
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? Colors.white : const Color(0xFFCBD5E1),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTripPlanSection() {
    final int totalMinutes = (widget.profile.commuteHours * 60).round();
    final int safeTotal = totalMinutes > 0 ? totalMinutes : 60;
    final int zikrMins = (safeTotal * 0.25).round();
    final int audioMins = (safeTotal * 0.40).round();
    final int cardsMins = safeTotal - zikrMins - audioMins;
    final String hardest = _hardestSubjectName();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'تقسيمة وقت طريقك النهارده ✨',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'علّم على اللي تخلصه في المواصلات عشان تحس بإنجازك:',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
        ),
        const SizedBox(height: 12),
        _tripTaskCard(
          index: 0,
          icon: Icons.mosque_rounded,
          color: const Color(0xFF10B981),
          title: 'ورد القرآن وأذكار الصباح/المساء ($zikrMins دقيقة)',
          subtitle: 'افتح السبحة واقرأ صفحتين قرآن وإنت رايح وصفحتين وإنت راجع.',
          actionLabel: 'افتح السبحة',
          onAction: () => setState(() => _section = 2),
        ),
        const SizedBox(height: 10),
        _tripTaskCard(
          index: 1,
          icon: Icons.headphones_rounded,
          color: const Color(0xFF38BDF8),
          title: 'ملخص صوتي لمحاضرة "$hardest" ($audioMins دقيقة)',
          subtitle:
              'حط السماعة واسمع شرح سريع أو ريكورد محاضرة من غير ما تجهد عينك في المواصلات.',
        ),
        const SizedBox(height: 10),
        _tripTaskCard(
          index: 2,
          icon: Icons.style_rounded,
          color: const Color(0xFFF59E0B),
          title: 'مراجعة بطاقات Flashcards ($cardsMins دقيقة)',
          subtitle: _cards.isEmpty
              ? 'لسه معندكش بطاقات.. ضيف أهم القوانين والتعريفات عشان تقلّبهم في الطريق.'
              : 'عندك ${_cards.length} بطاقة جاهزة للمراجعة السريعة بضغطة واحدة.',
          actionLabel: 'راجع البطاقات',
          onAction: () => setState(() => _section = 1),
        ),
      ],
    );
  }

  Widget _tripTaskCard({
    required int index,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final bool done = _tripTasksDone[index];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: done,
                  activeColor: const Color(0xFF10B981),
                  onChanged: (v) {
                    setState(() => _tripTasksDone[index] = v ?? false);
                  },
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withAlpha(41),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: Text(actionLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFlashcardsSection() {
    final List<String> filterOptions = [
      'الكل',
      ...widget.subjects.map((e) => e.name),
    ];
    final List<FlashcardItem> filtered = _filterSubject == 'الكل'
        ? _cards
        : _cards.where((c) => c.subjectName == _filterSubject).toList();

    int safeIndex = _cardIndex;
    if (safeIndex < 0) safeIndex = 0;
    if (filtered.isNotEmpty && safeIndex >= filtered.length) {
      safeIndex = filtered.length - 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'بطاقات المراجعة السريعة 🧠',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _openAddFlashcardSheet,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('بطاقة جديدة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filterOptions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final String sub = filterOptions[i];
              return ChoiceChip(
                label: Text(sub),
                selected: _filterSubject == sub,
                selectedColor: const Color(0xFF6366F1),
                onSelected: (_) {
                  setState(() {
                    _filterSubject = sub;
                    _cardIndex = 0;
                    _showAnswer = false;
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.style_outlined,
                    size: 46,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'مفيش بطاقات هنا لسه.. ضيف أهم التعريفات أو القوانين عشان تراجعها بضغطة واحدة وإنت في المواصلات!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF94A3B8), height: 1.5),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _openAddFlashcardSheet,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('أضف أول بطاقة'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          GestureDetector(
            onTap: () => setState(() => _showAnswer = !_showAnswer),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              constraints: const BoxConstraints(minHeight: 220),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _showAnswer
                      ? [const Color(0xFF065F46), const Color(0xFF0F766E)]
                      : [const Color(0xFF1E293B), const Color(0xFF312E81)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _showAnswer
                      ? const Color(0xFF10B981)
                      : const Color(0xFF6366F1),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(0, 0, 0, 0.25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          filtered[safeIndex].subjectName,
                          style: const TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        _showAnswer ? 'الإجابة ✅' : 'السؤال ❓',
                        style: TextStyle(
                          color: _showAnswer
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFFC7D2FE),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      _showAnswer
                          ? filtered[safeIndex].answer
                          : filtered[safeIndex].question,
                      key: ValueKey('${filtered[safeIndex].id}_$_showAnswer'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'اضغط على البطاقة عشان تقلّبها 👆',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: safeIndex > 0
                    ? () {
                        setState(() {
                          _cardIndex = safeIndex - 1;
                          _showAnswer = false;
                        });
                      }
                    : null,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('السابق'),
              ),
              Row(
                children: [
                  Text(
                    '${safeIndex + 1} / ${filtered.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف البطاقة',
                    onPressed: () => _deleteFlashcard(filtered[safeIndex]),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: safeIndex < filtered.length - 1
                    ? () {
                        setState(() {
                          _cardIndex = safeIndex + 1;
                          _showAnswer = false;
                        });
                      }
                    : null,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('التالي'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTasbeehSection() {
    final String currentZikr = AppData.azkarList[_zikrIndex];
    final int inCycle = _sessionTasbeeh == 0
        ? 0
        : (_sessionTasbeeh % 33 == 0 ? 33 : _sessionTasbeeh % 33);
    final double progress = inCycle / 33.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _zikrIndex = (_zikrIndex - 1 + AppData.azkarList.length) %
                              AppData.azkarList.length;
                          _sessionTasbeeh = 0;
                        });
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    const Text(
                      'الذكر الحالي 📿',
                      style: TextStyle(
                        color: Color(0xFF34D399),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _zikrIndex =
                              (_zikrIndex + 1) % AppData.azkarList.length;
                          _sessionTasbeeh = 0;
                        });
                      },
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  currentZikr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: GestureDetector(
            onTap: _incrementTasbeeh,
            child: SizedBox(
              width: 210,
              height: 210,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 11,
                    backgroundColor: const Color(0xFF1E293B),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                  ),
                  Container(
                    margin: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF065F46), Color(0xFF047857)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$_sessionTasbeeh',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '$inCycle / 33',
                          style: const TextStyle(
                            color: Color(0xFFA7F3D0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'اضغط للتسبيح',
                          style: TextStyle(
                            color: Color(0xFFD1FAE5),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: () => setState(() => _sessionTasbeeh = 0),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('تصفير الجلسة'),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: _totalTasbeeh > 0 ? _resetTotalTasbeeh : null,
              icon: const Icon(Icons.delete_sweep_rounded, size: 18),
              label: Text('الإجمالي: $_totalTasbeeh'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.menu_book_rounded, color: Color(0xFFF59E0B), size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'تذكير ورد القرآن: لو قرأت صفحتين بس وإنت رايح الكلية وصفحتين وإنت راجع، هتختم القرآن في أقل من 5 شهور وإنت في المواصلات! 📖✨',
                    style: TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}