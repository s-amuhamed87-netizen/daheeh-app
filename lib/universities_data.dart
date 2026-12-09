import 'package:flutter/material.dart';

class UniversityModel {
  final String id;
  final String name;
  final String shortName;
  final Color brandColor;

  const UniversityModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.brandColor,
  });
}

class UniversitiesData {
  static const List<UniversityModel> egyptianUniversities = [
    UniversityModel(id: 'AZU', name: 'جامعة الأزهر', shortName: 'AZU', brandColor: Color(0xFF047857)),
    UniversityModel(id: 'ZC', name: 'جامعة زويل للعلوم والتكنولوجيا', shortName: 'ZC', brandColor: Color(0xFF0284C7)),
    UniversityModel(id: 'CU', name: 'جامعة القاهرة', shortName: 'CU', brandColor: Color(0xFF1D4ED8)),
    UniversityModel(id: 'ASU', name: 'جامعة عين شمس', shortName: 'ASU', brandColor: Color(0xFFB91C1C)),
    UniversityModel(id: 'HU', name: 'جامعة حلوان', shortName: 'HU', brandColor: Color(0xFF0369A1)),
    UniversityModel(id: 'MANS', name: 'جامعة المنصورة', shortName: 'MANS', brandColor: Color(0xFF15803D)),
    UniversityModel(id: 'ZU', name: 'جامعة الزقازيق', shortName: 'ZU', brandColor: Color(0xFF4338CA)),
    UniversityModel(id: 'BU', name: 'جامعة بنها', shortName: 'BU', brandColor: Color(0xFF0F766E)),
    UniversityModel(id: 'ALEXU', name: 'جامعة الإسكندرية', shortName: 'ALEXU', brandColor: Color(0xFF1E40AF)),
    UniversityModel(id: 'AUN', name: 'جامعة أسيوط', shortName: 'AUN', brandColor: Color(0xFF6D28D9)),
    UniversityModel(id: 'SCU', name: 'جامعة قناة السويس', shortName: 'SCU', brandColor: Color(0xFF0E7490)),
    UniversityModel(id: 'TU', name: 'جامعة طنطا', shortName: 'TU', brandColor: Color(0xFFB45309)),
    UniversityModel(id: 'MTI', name: 'الجامعة الحديثة للتكنولوجيا والمعلومات', shortName: 'MTI', brandColor: Color(0xFF1D4ED8)),
    UniversityModel(id: 'AUC', name: 'الجامعة الأمريكية بالقاهرة', shortName: 'AUC', brandColor: Color(0xFF1E3A8A)),
    UniversityModel(id: 'BUE', name: 'الجامعة البريطانية في مصر', shortName: 'BUE', brandColor: Color(0xFFDC2626)),
    UniversityModel(id: 'GUC', name: 'الجامعة الألمانية بالقاهرة', shortName: 'GUC', brandColor: Color(0xFFD97706)),
    UniversityModel(id: 'UFE', name: 'الجامعة الفرنسية في مصر', shortName: 'UFE', brandColor: Color(0xFF2563EB)),
    UniversityModel(id: 'ERU', name: 'الجامعة المصرية الروسية', shortName: 'ERU', brandColor: Color(0xFFBE123C)),
    UniversityModel(id: 'ECU', name: 'الجامعة المصرية الصينية', shortName: 'ECU', brandColor: Color(0xFFDC2626)),
    UniversityModel(id: 'EJUST', name: 'الجامعة المصرية اليابانية', shortName: 'E-JUST', brandColor: Color(0xFFE11D48)),
    UniversityModel(id: 'MUST', name: 'جامعة مصر للعلوم والتكنولوجيا', shortName: 'MUST', brandColor: Color(0xFF059669)),
    UniversityModel(id: 'GU', name: 'جامعة الجلالة', shortName: 'GU', brandColor: Color(0xFF0284C7)),
    UniversityModel(id: 'KSIU', name: 'جامعة الملك سلمان الدولية', shortName: 'KSIU', brandColor: Color(0xFFD97706)),
    UniversityModel(id: 'BUC', name: 'جامعة بدر بالقاهرة', shortName: 'BUC', brandColor: Color(0xFF7C3AED)),
    UniversityModel(id: 'SU', name: 'جامعة سيناء', shortName: 'SU', brandColor: Color(0xFF0D9488)),
    UniversityModel(id: 'O6U', name: 'جامعة 6 أكتوبر', shortName: 'O6U', brandColor: Color(0xFF2563EB)),
    UniversityModel(id: 'FUE', name: 'جامعة المستقبل في مصر', shortName: 'FUE', brandColor: Color(0xFF991B1B)),
    UniversityModel(id: 'NU', name: 'جامعة النيل', shortName: 'NU', brandColor: Color(0xFF0369A1)),
    UniversityModel(id: 'EUI', name: 'جامعة مصر للمعلوماتية', shortName: 'EUI', brandColor: Color(0xFF4F46E5)),
    UniversityModel(id: 'MSA', name: 'جامعة أكتوبر للعلوم الحديثة والآداب', shortName: 'MSA', brandColor: Color(0xFF059669)),
    UniversityModel(id: 'OTHER', name: 'جامعة أخرى / معهد عالي', shortName: 'أخرى', brandColor: Color(0xFF64748B)),
  ];

  static const List<String> generalFaculties = [
    'كلية الهندسة',
    'كلية الطب البشري',
    'كلية الحاسبات والذكاء الاصطناعي',
    'كلية الصيدلة',
    'كلية طب الأسنان',
    'كلية العلاج الطبيعي',
    'كلية التمريض',
    'كلية العلوم',
    'كلية التجارة وإدارة الأعمال',
    'كلية الحقوق',
    'كلية الاقتصاد والعلوم السياسية',
    'كلية الألسن واللغات والترجمة',
    'كلية الإعلام',
    'كلية الآداب',
    'كلية التربية',
    'كلية الفنون الجميلة',
    'كلية الفنون التطبيقية',
    'كلية الزراعة',
    'كلية الطب البيطري',
    'كلية الآثار والسياحة والفنادق',
    'كلية تكنولوجيا العلوم الصحية التطبيقية',
    'كلية أخرى',
  ];

  // الكليات الخاصة بجامعة الأزهر فقط
  static const List<String> azharSpecialFaculties = [
    'كلية أصول الدين (الأزهر)',
    'كلية الشريعة والقانون (الأزهر)',
    'كلية اللغة العربية (الأزهر)',
    'كلية الدراسات الإسلامية والعربية (الأزهر)',
    'كلية الدعوة الإسلامية (الأزهر)',
    'كلية القرآن الكريم للقراءات وعلومها (الأزهر)',
    'كلية التربية الرياضية (الأزهر)',
  ];
}