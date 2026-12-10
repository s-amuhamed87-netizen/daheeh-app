import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_data.dart';
import 'app_storage.dart';

class _ChatMsg {
  final String role;
  final String text;

  const _ChatMsg({required this.role, required this.text});
}

class AiChatScreen extends StatefulWidget {
  final StudentProfile profile;
  final List<SubjectModel> subjects;

  const AiChatScreen({
    super.key,
    required this.profile,
    required this.subjects,
  });

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMsg> _messages = [];
  bool _sending = false;
  String _geminiKey = '';

  static const List<String> _quickPrompts = [
    'اشرحلي مفهوم صعب ببساطة',
    'اعملي أسئلة كويز مراجعة',
    'ازاي ألمّ المادة قبل الامتحان؟',
    'لخّصلي خطة مذاكرة سريعة',
  ];

  @override
  void initState() {
    super.initState();
    _loadKey();
    _messages.add(
      _ChatMsg(
        role: 'assistant',
        text:
            'أهلاً يا ${widget.profile.name} 👋 أنا "دحيح AI" مساعدك الجامعي!\n'
            'عارف إنك في ${widget.profile.faculty} (${widget.profile.universityName}). '
            'اسألني في أي مادة، اطلب شرح أو تلخيص أو أسئلة امتحان، وهساعدك فوراً بالعامية المصرية 🚀',
      ),
    );
  }

  Future<void> _loadKey() async {
    final key = await AppStorage.loadAiApiKey();
    if (!mounted) return;
    setState(() => _geminiKey = key);
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _buildSystemPrompt() {
    final subNames = widget.subjects.isEmpty
        ? 'غير محددة'
        : widget.subjects.map((e) => '${e.name} (${e.difficulty})').join('، ');
    return 'أنت "دحيح AI"، مساعد ذكي لطلبة الجامعات في مصر. '
        'تحدث بالعامية المصرية الودودة والواضحة والمنظمة. '
        'بيانات الطالب: الاسم ${widget.profile.name}، الجامعة ${widget.profile.universityName}، '
        'الكلية ${widget.profile.faculty}، التخصص ${widget.profile.major}، '
        'المواد: $subNames. '
        'قدّم إجابات دقيقة ومختصرة وعملية تساعده يفهم ويحل في الامتحان.';
  }

  Future<void> _sendMessage([String? customText]) async {
    final text = (customText ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;

    _inputCtrl.clear();
    setState(() {
      _messages.add(_ChatMsg(role: 'user', text: text));
      _sending = true;
    });
    _scrollToBottom();

    String reply;
    try {
      if (_geminiKey.isNotEmpty) {
        reply = await _askGemini(text, _geminiKey);
      } else {
        reply = await _askFreeOnlineAi(text);
      }
    } catch (_) {
      reply =
          'معلش يا بطل، الاتصال بالسيرفر وقف لحظة أو النت ضعيف 📶\n'
          'تأكد إن الإنترنت شغال وجرب تبعت سؤالك تاني، أو اضغط على أيقونة الإعدادات ⚙️ فوق وحط مفتاح Gemini مجاني عشان الرد يبقى صاروخ!';
    }

    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMsg(role: 'assistant', text: reply));
      _sending = false;
    });
    _scrollToBottom();
  }

  Future<String> _askGemini(String userText, String apiKey) async {
    final models = ['gemini-2.5-flash', 'gemini-2.0-flash'];
    for (final model in models) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
      );
      final body = jsonEncode({
        'system_instruction': {
          'parts': [
            {'text': _buildSystemPrompt()},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': userText},
            ],
          },
        ],
      });

      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 25));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(res.bodyBytes));
        if (decoded is Map) {
          final candidates = decoded['candidates'];
          if (candidates is List && candidates.isNotEmpty) {
            final first = candidates[0];
            if (first is Map) {
              final content = first['content'];
              if (content is Map) {
                final parts = content['parts'];
                if (parts is List && parts.isNotEmpty) {
                  final part0 = parts[0];
                  if (part0 is Map) {
                    final answer = (part0['text'] ?? '').toString().trim();
                    if (answer.isNotEmpty) return answer;
                  }
                }
              }
            }
          }
        }
      }
    }
    return _askFreeOnlineAi(userText);
  }

  Future<String> _askFreeOnlineAi(String userText) async {
    final uri = Uri.parse('https://text.pollinations.ai/openai');
    final recent = _messages.length > 6
        ? _messages.sublist(_messages.length - 6)
        : _messages;

    final apiMessages = [
      {'role': 'system', 'content': _buildSystemPrompt()},
      for (final m in recent)
        {
          'role': m.role == 'user' ? 'user' : 'assistant',
          'content': m.text,
        },
    ];

    final res = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'model': 'openai',
            'messages': apiMessages,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (res.statusCode == 200) {
      final raw = utf8.decode(res.bodyBytes).trim();
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final choices = decoded['choices'];
          if (choices is List && choices.isNotEmpty) {
            final first = choices[0];
            if (first is Map) {
              final msg = first['message'];
              if (msg is Map) {
                final content = (msg['content'] ?? '').toString().trim();
                if (content.isNotEmpty) return content;
              }
            }
          }
        }
      } catch (_) {
        if (raw.isNotEmpty) return raw;
      }
    }

    final fallbackUri = Uri.parse('https://text.pollinations.ai/');
    final fallbackRes = await http
        .post(
          fallbackUri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'messages': [
              {'role': 'system', 'content': _buildSystemPrompt()},
              {'role': 'user', 'content': userText},
            ],
            'model': 'openai',
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (fallbackRes.statusCode == 200) {
      final text = utf8.decode(fallbackRes.bodyBytes).trim();
      if (text.isNotEmpty) return text;
    }

    throw Exception('AI server unreachable');
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openApiKeySettings() async {
    final ctrl = TextEditingController(text: _geminiKey);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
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
                'إعدادات محرك الذكاء الاصطناعي ⚙️',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'دحيح AI شغال مجاناً من غير مفتاح. لو عايز سرعة أعلى وقدرات Gemini الرسمية، تقدر تجيب مفتاح مجاني من aistudio.google.com وتحطه هنا:',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  labelText: 'Gemini API Key (اختياري)',
                  hintText: 'AIzaSy...',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final val = ctrl.text.trim();
                  await AppStorage.saveAiApiKey(val);
                  if (!mounted) return;
                  setState(() => _geminiKey = val);
                  if (ctx.mounted) Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        val.isEmpty
                            ? 'تم التبديل للوضع المجاني التلقائي ✅'
                            : 'تم حفظ مفتاح Gemini بنجاح 🚀',
                      ),
                      backgroundColor: const Color(0xFF059669),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'حفظ الإعدادات',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        title: Column(
          children: [
            const Text(
              'دحيح AI ✨',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              _geminiKey.isNotEmpty
                  ? 'Gemini Turbo متصل'
                  : 'متصل أونلاين (مجاني)',
              style: const TextStyle(color: Color(0xFF10B981), fontSize: 11),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'إعدادات مفتاح Gemini',
            icon: const Icon(Icons.settings_rounded),
            onPressed: _openApiKeySettings,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _quickPrompts.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                return ActionChip(
                  label: Text(
                    _quickPrompts[i],
                    style: const TextStyle(fontSize: 12),
                  ),
                  onPressed:
                      _sending ? null : () => _sendMessage(_quickPrompts[i]),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (context, i) {
                if (_sending && i == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'دحيح بيفكر ويكتبلك الإجابة...',
                            style: TextStyle(color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = _messages[i];
                final isUser = msg.role == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.82,
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF6366F1)
                          : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: isUser
                          ? null
                          : Border.all(color: const Color(0xFF334155)),
                    ),
                    child: SelectableText(
                      msg.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        height: 1.55,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: 'اسأل دحيح AI في أي مادة...',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : () => _sendMessage(),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}