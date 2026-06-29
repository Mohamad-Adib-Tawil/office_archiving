import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/models/item.dart';

void main() {
  group('ItemSection', () {
    final item = ItemSection(
      id: 1,
      name: 'Invoice 2026',
      filePath: '/docs/invoice.pdf',
      fileType: 'pdf',
      idSection: 10,
    );

    test('toMap produces correct keys', () {
      final map = item.toMap();
      expect(map['id'], 1);
      expect(map['name'], 'Invoice 2026');
      expect(map['filePath'], '/docs/invoice.pdf');
      expect(map['fileType'], 'pdf');
      expect(map['sectionId'], 10);
    });

    test('fromMap round-trips toMap', () {
      expect(ItemSection.fromMap(item.toMap()), item);
    });

    test('fromMap handles null filePath and fileType', () {
      final map = {'id': 2, 'name': 'Doc', 'filePath': null, 'fileType': null, 'sectionId': 5};
      final result = ItemSection.fromMap(map);
      expect(result.filePath, isNull);
      expect(result.fileType, isNull);
    });

    test('toJson / fromJson round-trip', () {
      expect(ItemSection.fromJson(item.toJson()), item);
    });

    test('copyWith replaces name via itemName param', () {
      final copy = item.copyWith(itemName: 'New Name');
      expect(copy.name, 'New Name');
      expect(copy.id, item.id);
      expect(copy.idSection, item.idSection);
    });

    test('copyWith with no args returns equivalent object', () {
      final copy = item.copyWith();
      expect(copy, item);
    });

    test('copyWith replaces id and sectionId', () {
      final copy = item.copyWith(id: 99, idSection: 20);
      expect(copy.id, 99);
      expect(copy.idSection, 20);
      expect(copy.name, item.name);
    });

    test('equality is value-based', () {
      final other = ItemSection(id: 1, name: 'Invoice 2026', filePath: '/docs/invoice.pdf', fileType: 'pdf', idSection: 10);
      expect(item, other);
    });

    test('different id produces inequality', () {
      final other = ItemSection(id: 2, name: 'Invoice 2026', filePath: '/docs/invoice.pdf', fileType: 'pdf', idSection: 10);
      expect(item, isNot(other));
    });
  });
}
