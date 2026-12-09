import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'universities_data.dart';
import 'subjects_schedule_screen.dart';

class StudentInfoScreen extends StatefulWidget {
  const StudentInfoScreen({super.key});

  @override
  State<StudentInfoScreen> createState() => _StudentInfoScreenState();
}

class _StudentInfoScreenState extends State<StudentInfoScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _majorController = TextEditingController();

  UniversityModel? _selectedUniversity;
  String? _selectedFaculty;

  // قائمة الكليات اللي بتتحدث تلقائياً لو اختار الأزهر
  List<String> get _availableFaculties {
    if (_selectedUniversity?.id == 'AZU') {
      return [
        ...UniversitiesData.azharSpecialFaculties,
        ...UniversitiesData.generalFaculties,
      ];
    }
    return UniversitiesData.generalFaculties;
  }

  void _openUniversityPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredList = UniversitiesData.egyptianUniversities.where((uni) {
              return uni.name.contains(searchQuery) ||
                  uni.shortName.toLowerCase().contains(searchQuery.toLowerCase());
            }).toList();

            return Directionality(
              textDirection: TextDirection.rtl,
              child: DraggableScrollableSheet(
                initialChildSize: 0.8,
                minChildSize: 0.5,
                maxChildSize: 0.92,
                expand: false,
                builder: (_, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Container(
                          width: 45,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'اختار جامعتك 🎓',
                          style: GoogleFonts.cairo(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          onChanged: (val) => setModalState(() => searchQuery = val),
                          style: GoogleFonts.cairo(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'ابحث باسم الجامعة أو اختصارها (مثلاً: زويل أو ZC)...',
                            hintStyle: GoogleFonts.cairo(color: Colors.white54, fontSize: 13),
                            prefixIcon: const Icon(Icons.search, color: Color(0xFF38BDF8)),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.06),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            itemCount: filteredList.length,
                            separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
                            itemBuilder: (context, index) {
                              final uni = filteredList[index];
                              final isSelected = _selectedUniversity?.id == uni.id;
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                                leading: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: uni.brandColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: uni.brandColor, width: 1.5),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    uni.shortName,
                                    textDirection: TextDirection.ltr,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  uni.name,
                                  style: GoogleFonts.cairo(
                                    fontSize: 15,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    color: isSelected ? const Color(0xFF38BDF8) : Colors.white,
                                  ),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle, color: Color(0xFF38BDF8))
                                    : const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white38),
                                onTap: () {
                                  setState(() {
                                    _selectedUniversity = uni;
                                    if (uni.id != 'AZU' &&
                                        UniversitiesData.azharSpecialFaculties.contains(_selectedFaculty)) {
                                      _selectedFaculty = null;
                                    }
                                  });
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _openFacultyPicker() {
    if (_selectedUniversity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('اختار جامعتك الأول يا بطل!', style: GoogleFonts.cairo()),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredFaculties = _availableFaculties
                .where((fac) => fac.contains(searchQuery))
                .toList();

            return Directionality(
              textDirection: TextDirection.rtl,
              child: DraggableScrollableSheet(
                initialChildSize: 0.75,
                minChildSize: 0.5,
                maxChildSize: 0.9,
                expand: false,
                builder: (_, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Container(
                          width: 45,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'اختار كليتك 🏛️',
                          style: GoogleFonts.cairo(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (_selectedUniversity?.id == 'AZU')
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '✨ تم إظهار الكليات الشرعية والعربية الخاصة بجامعة الأزهر',
                              style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF10B981)),
                            ),
                          ),
                        const SizedBox(height: 14),
                        TextField(
                          onChanged: (val) => setModalState(() => searchQuery = val),
                          style: GoogleFonts.cairo(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'ابحث عن كليتك...',
                            hintStyle: GoogleFonts.cairo(color: Colors.white54, fontSize: 13),
                            prefixIcon: const Icon(Icons.search, color: Color(0xFF38BDF8)),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.06),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            itemCount: filteredFaculties.length,
                            separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
                            itemBuilder: (context, index) {
                              final fac = filteredFaculties[index];
                              final isAzharSpecial = UniversitiesData.azharSpecialFaculties.contains(fac);
                              return ListTile(
                                leading: Icon(
                                  isAzharSpecial ? Icons.mosque_rounded : Icons.account_balance_rounded,
                                  color: isAzharSpecial ? const Color(0xFF10B981) : const Color(0xFF38BDF8),
                                ),
                                title: Text(
                                  fac,
                                  style: GoogleFonts.cairo(fontSize: 15, color: Colors.white),
                                ),
                                onTap: () {
                                  setState(() => _selectedFaculty = fac);
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _validateAndContinue() {
    if (_nameController.text.trim().isEmpty ||
        _selectedUniversity == null ||
        _selectedFaculty == null ||
        _majorController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'كمّل كل بياناتك الأول عشان نظبطلك الخطة على مقاسك بالظبط 😉',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: Colors.redAccent.shade700,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubjectsScheduleScreen(
          studentName: _nameController.text.trim(),
          university: _selectedUniversity!,
          faculty: _selectedFaculty!,
          major: _majorController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: const LinearProgressIndicator(
                        value: 0.25,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '1 / 4',
                    style: GoogleFonts.poppins(color: const Color(0xFF38BDF8), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              Text(
                'استعنا بالله.. يلا نلمّ الليلة ونقفل الترم ده! 💪🔥',
                style: GoogleFonts.cairo(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'عرّفنا بنفسك الأول عشان دحيح يفهم نظام كليتك:',
                style: GoogleFonts.cairo(fontSize: 14, color: Colors.white60),
              ),
              const SizedBox(height: 28),

              _buildLabel('اسمك إيه يا بطل؟'),
              TextField(
                controller: _nameController,
                style: GoogleFonts.cairo(color: Colors.white),
                decoration: _inputDecoration('اكتب اسمك هنا (مثلاً: عبدالله)...', Icons.person_rounded),
              ),
              const SizedBox(height: 20),

              _buildLabel('جامعتك إيه؟'),
              InkWell(
                onTap: _openUniversityPicker,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B).withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedUniversity != null ? const Color(0xFF38BDF8) : Colors.white12,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (_selectedUniversity != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _selectedUniversity!.brandColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _selectedUniversity!.shortName,
                            style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ] else ...[
                        const Icon(Icons.school_rounded, color: Color(0xFF38BDF8)),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(
                          _selectedUniversity?.name ?? 'اختار جامعتك من القائمة...',
                          style: GoogleFonts.cairo(
                            color: _selectedUniversity != null ? Colors.white : Colors.white54,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              _buildLabel('كليتك إيه؟'),
              InkWell(
                onTap: _openFacultyPicker,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B).withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedFaculty != null ? const Color(0xFF38BDF8) : Colors.white12,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_rounded, color: Color(0xFF38BDF8)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedFaculty ?? 'اختار كليتك...',
                          style: GoogleFonts.cairo(
                            color: _selectedFaculty != null ? Colors.white : Colors.white54,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              _buildLabel('تخصصك / قسمك إيه؟'),
              TextField(
                controller: _majorController,
                style: GoogleFonts.cairo(color: Colors.white),
                decoration: _inputDecoration('اكتب تخصصك بإيدك (مثلاً: إعدادي هندسة، برمجيات)...', Icons.biotech_rounded),
              ),
              const SizedBox(height: 36),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _validateAndContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF38BDF8),
                    foregroundColor: const Color(0xFF090D16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'يلا نكمل على جدول المواد',
                        style: GoogleFonts.cairo(fontSize: 17, fontWeight: FontWeight.bold),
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, right: 4.0),
      child: Text(
        text,
        style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.cairo(color: Colors.white54, fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFF38BDF8)),
      filled: true,
      fillColor: const Color(0xFF1E293B).withOpacity(0.7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.white12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.white12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
      ),
    );
  }
}