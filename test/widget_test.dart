import 'package:flutter_test/flutter_test.dart';
import 'package:student_lifeline/app_data.dart';

void main() {
  test('AppData loads universities and Azhar faculties properly', () {
    expect(AppData.universities.length, 31);
    final azharFaculties = AppData.getFacultiesFor('جامعة الأزهر');
    final cairoFaculties = AppData.getFacultiesFor('جامعة القاهرة');
    expect(azharFaculties.contains('كلية أصول الدين'), isTrue);
    expect(cairoFaculties.contains('كلية أصول الدين'), isFalse);
  });
}