import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/services/document_storage_service.dart';

void main() {
  final storage = DocumentStorageService.instance;

  group('DocumentStorageService.sanitizeStem', () {
    test('removes leading/trailing spaces', () {
      expect(storage.sanitizeStem('  hello  '), 'hello');
    });

    test('replaces unsafe chars with underscores', () {
      expect(storage.sanitizeStem('Invoice #2026 / نسخة'), 'Invoice_2026_نسخة');
    });

    test('preserves Arabic text', () {
      expect(storage.sanitizeStem('مستند رسمي'), 'مستند_رسمي');
    });

    test('collapses multiple unsafe chars into single underscore', () {
      // Multiple spaces/special chars collapse to one _
      final result = storage.sanitizeStem('a   b');
      expect(result.contains('__'), isFalse);
      expect(result, 'a_b');
    });

    test('handles all-safe input unchanged', () {
      expect(storage.sanitizeStem('MyDocument2026'), 'MyDocument2026');
    });

    test('handles mixed Arabic + Latin + numbers', () {
      final result = storage.sanitizeStem('Report 2026 تقرير');
      expect(result, isNotEmpty);
      expect(result.contains('Report'), isTrue);
      expect(result.contains('تقرير'), isTrue);
    });

    test('full round-trip from test/widget_test original case', () {
      expect(
        storage.sanitizeStem('  Invoice #2026 / نسخة  '),
        'Invoice_2026_نسخة',
      );
    });
  });
}
