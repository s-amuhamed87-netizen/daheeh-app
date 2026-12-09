import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'subjects_schedule_screen.dart';

class AiTutorScreen extends StatefulWidget {
  final String studentName;
  final String faculty;
  final String major;
  final List<SubjectItem> subjects;
  final String? initialPrompt;

  const AiTutorScreen({
    super.key,
    required this.studentName,
    required this.faculty,
    required this.major,
    required this.subjects,
    this.initialPrompt,
  });

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // مفتاح Gemini API (يمكن للطالب إدخاله من أيقونة المفتاح بالأعلى)
  String _apiKey = '';
  late String _selectedSubject;
  bool _isLoading = false;

  final List<dynamic> _messages = [];

  @override
  void initState() {
    super.initState();
    _selectedSubject = widget.subjects.isNotEmpty ? widget.subjects.first.name : 'مواد الكلية';
    _messages.add({
      'isUser': false,
      'text': 'أهلاً يا ${widget.studentName}! أنا مساعدك الذكي في «دحيح» 🤖✨\nاختار المادة فوق واسألني في أي جزئية مش فاهمها، أو قولي ألخصلك محاضرة أو أعملك كويز سريع!',
    });

    if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
      _messageController.text = widget.initialPrompt!;
    }
  }

  @override
  void didUpdateWidget(covariant AiTutorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPrompt != null && widget.initialPrompt != oldWidget.initialPrompt) {
      _messageController.text = widget.initialPrompt!;
    }
  }

  void _openApiKeyDialog() {
    final keyController = TextEditingController(text: _apiKey);
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          title: Text('ربط مفتاح Gemini AI 🔑', style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'حط مفتاح Gemini API المجاني من Google AI Studio عشان تفعّل الشرح المباشر بالإنترنت:',
                style: GoogleFonts.cairo(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: keyController,
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'AIzaSy...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء', style: GoogleFonts.cairo(color: Colors.white54))),
            ElevatedButton(
              onPressed: () {
                setState(() => _apiKey = keyController.text.trim());
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.black),
              child: Text('حفظ المفتاح', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'isUser': true, 'text': text});
      _messageController.clear();
      _isLoading = true;
    });
    _scrollToBottom();

    if (_apiKey.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _isLoading = false;
        _messages.add({
          'isUser': false,
          'text': '⚠️ عشان أرد عليك بالذكاء الاصطناعي الحقيقي بالإنترنت، دوس على علامة المفتاح 🔑 فوق وحط مفتاح Gemini API بتاعك الأول!',
        });
      });
      _scrollToBottom();
      return;
    }

    try {
      final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey');
      final systemPrompt =
          'أنت مساعد دراسي ذكي جوه تطبيق "دحيح" للطلاب الجامعيين في مصر. الطالب اسمه ${widget.studentName} في كلية ${widget.faculty} تخصص ${widget.major}، وبيذاكر حالياً مادة "$_selectedSubject". اشرح بالعامية المصرية البسيطة والواضحة وبأسلوب مشجع ومنظم.';

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': '$systemPrompt\n\nسؤال الطالب: $text'}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final reply = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? 'معلش حصلت مشكلة بسيطة، جرب تسأل تاني!';
        setState(() {
          _messages.add({'isUser': false, 'text': reply});
        });
      } else {
        setState(() {
          _messages.add({'isUser': false, 'text': '❌ تأكد من صحة مفتاح الـ API أو اتصال الإنترنت (كود الخطأ: ${response.statusCode})'});
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({'isUser': false, 'text': '❌ تعذر الاتصال بالإنترنت حالياً، اتأكد من الشبكة وجرب تاني.'});
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // الهيدر
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('اسأل دحيح AI 🤖', style: GoogleFonts.cairo(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text('معيدك الذكي متاح 24 ساعة بالعامية المصرية', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 11)),
                  ],
                ),
              ),
              IconButton(
                onPressed: _openApiKeyDialog,
                tooltip: 'إعداد مفتاح Gemini API',
                icon: Icon(Icons.vpn_key_rounded, color: _apiKey.isEmpty ? Colors.orangeAccent : const Color(0xFF10B981)),
              ),
            ],
          ),
        ),

        // اختيار المادة
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedSubject,
                isExpanded: true,
                dropdownColor: const Color(0xFF1E293B),
                style: GoogleFonts.cairo(color: const Color(0xFF38BDF8), fontSize: 13, fontWeight: FontWeight.bold),
                items: widget.subjects.map((s) => DropdownMenuItem(value: s.name, child: Text('المادة الحالية: ${s.name}'))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSubject = val);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // الرسائل
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              final bool isUser = msg['isUser'];
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                  decoration: BoxDecoration(
                    color: isUser ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    msg['text'],
                    style: GoogleFonts.cairo(
                      color: isUser ? const Color(0xFF090D16) : Colors.white,
                      fontSize: 13.5,
                      fontWeight: isUser ? FontWeight.bold : FontWeight.normal,
                      height: 1.5,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        if (_isLoading)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('دحيح بيفكر وبيجهز الشرح... ⏳', style: GoogleFonts.cairo(color: const Color(0xFF10B981), fontSize: 12)),
          ),

        // مربع الإرسال
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          color: const Color(0xFF0F172A),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  style: GoogleFonts.cairo(color: Colors.white, fontSize: 14),
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: 'اسأل في المادة أو اطلب ملخص...',
                    hintStyle: GoogleFonts.cairo(color: Colors.white38, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF1E293B),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: const Color(0xFF10B981),
                radius: 23,
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, color: Color(0xFF090D16), size: 20),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}