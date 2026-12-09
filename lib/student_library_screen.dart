import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'subjects_schedule_screen.dart';

class StudyMaterialFile {
  final String fileName;
  final String subjectName;
  final String category;
  final String extension;

  StudyMaterialFile({
    required this.fileName,
    required this.subjectName,
    required this.category,
    required this.extension,
  });
}

class StudentLibraryScreen extends StatefulWidget {
  final List<SubjectItem> subjects;
  final Function(String subjectName, String fileName) onAskAiAboutFile;

  const StudentLibraryScreen({
    super.key,
    required this.subjects,
    required this.onAskAiAboutFile,
  });

  @override
  State<StudentLibraryScreen> createState() => _StudentLibraryScreenState();
}

class _StudentLibraryScreenState extends State<StudentLibraryScreen> {
  String _selectedSubjectFilter = 'الكل';
  final List<StudyMaterialFile> _files = [];

  Future<void> _pickAndAddFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'ppt', 'pptx', 'doc', 'docx', 'jpg', 'png'],
    );

    if (result == null || result.isEmpty) return;

    final picked = result.first;
    final fileName = picked.name;
    final ext = fileName.contains('.') ? fileName.split('.').last.toUpperCase() : 'FILE';

    String chosenSubject = widget.subjects.isNotEmpty ? widget.subjects.first.name : 'عام';
    String chosenCategory = 'سلايدات دكتور';

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('تصنيف الملف المرفوع 📂', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text(fileName, style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF38BDF8))),
                    const SizedBox(height: 16),
                    Text('تابع لمادة إيه؟', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(14)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: chosenSubject,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          style: GoogleFonts.cairo(color: Colors.white, fontSize: 14),
                          items: widget.subjects.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))).toList(),
                          onChanged: (val) {
                            if (val != null) setModalState(() => chosenSubject = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('نوع الملف:', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['سلايدات دكتور', 'كتاب / مرجع', 'ملخص / ورق'].map((cat) {
                        final isSelected = chosenCategory == cat;
                        return ChoiceChip(
                          label: Text(cat, style: GoogleFonts.cairo(color: isSelected ? Colors.black : Colors.white, fontSize: 12)),
                          selected: isSelected,
                          selectedColor: const Color(0xFF10B981),
                          backgroundColor: const Color(0xFF1E293B),
                          onSelected: (_) => setModalState(() => chosenCategory = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _files.insert(
                              0,
                              StudyMaterialFile(
                                fileName: fileName,
                                subjectName: chosenSubject,
                                category: chosenCategory,
                                extension: ext,
                              ),
                            );
                          });
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: const Color(0xFF090D16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text('حفظ في المكتبة ✓', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjectNames = ['الكل', ...widget.subjects.map((s) => s.name)];
    final filteredFiles = _selectedSubjectFilter == 'الكل'
        ? _files
        : _files.where((f) => f.subjectName == _selectedSubjectFilter).toList();

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('مكتبة الطالب المصنفة 📚', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ElevatedButton.icon(
                onPressed: _pickAndAddFile,
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: Text('رفع ملف', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF38BDF8),
                  foregroundColor: const Color(0xFF090D16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('كل سلايداتك وكتبك متقسمة حسب المادة في مكان واحد.', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 14),

          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: subjectNames.length,
              itemBuilder: (context, index) {
                final name = subjectNames[index];
                final isSelected = _selectedSubjectFilter == name;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSubjectFilter = name),
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isSelected ? const Color(0xFF38BDF8) : Colors.white12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      name,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? const Color(0xFF090D16) : Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          Expanded(
            child: filteredFiles.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.folder_open_rounded, size: 54, color: Colors.white24),
                        const SizedBox(height: 10),
                        Text('مفيش ملفات مرفوعة هنا لسه', style: GoogleFonts.cairo(color: Colors.white60, fontSize: 15)),
                        Text('دوس على "رفع ملف" فوق عشان تضيف سلايدات أو PDF', style: GoogleFonts.cairo(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredFiles.length,
                    itemBuilder: (context, idx) {
                      final file = filteredFiles[idx];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B).withOpacity(0.8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(file.extension, style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 11)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.fileName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${file.subjectName} • ${file.category}',
                                    style: GoogleFonts.cairo(color: const Color(0xFF38BDF8), fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'اسأل دحيح AI عن الملف ده',
                              icon: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF10B981)),
                              onPressed: () => widget.onAskAiAboutFile(file.subjectName, file.fileName),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}