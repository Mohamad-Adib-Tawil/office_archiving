import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/services/sqlite_service.dart';

import '../helpers/test_db.dart';

void main() {
  setUpAll(() => initTestDb());

  setUp(() async {
    // Fresh in-memory DB per test
    final db = await openTestDatabase();
    DatabaseService.db = db;
  });

  tearDown(() async {
    await DatabaseService.db.close();
  });

  // ─── Sections ────────────────────────────────────────────────────────────

  group('DatabaseService - sections', () {
    test('insertSection returns a positive id', () async {
      final id = await DatabaseService.instance.insertSection('HR');
      expect(id, greaterThan(0));
    });

    test('getAllSections returns inserted sections', () async {
      await DatabaseService.instance.insertSection('HR');
      await DatabaseService.instance.insertSection('Finance');
      final rows = await DatabaseService.instance.getAllSections();
      expect(rows.map((r) => r['name']).toSet(), {'HR', 'Finance'});
    });

    test('insertSection returns -1 for duplicate name', () async {
      await DatabaseService.instance.insertSection('HR');
      final result = await DatabaseService.instance.insertSection('HR');
      expect(result, -1);
    });

    test('updateSectionName renames section', () async {
      final id = await DatabaseService.instance.insertSection('Old');
      await DatabaseService.instance.updateSectionName(id, 'New');
      final rows = await DatabaseService.instance.getAllSections();
      expect(rows.first['name'], 'New');
    });

    test('updateSectionCover stores cover path', () async {
      final id = await DatabaseService.instance.insertSection('Marketing');
      await DatabaseService.instance.updateSectionCover(id, '/covers/mkt.jpg');
      final rows = await DatabaseService.instance.getAllSections();
      final row = rows.firstWhere((r) => r['id'] == id);
      expect(row['coverPath'], '/covers/mkt.jpg');
    });

    test('deleteSection removes the section', () async {
      final id = await DatabaseService.instance.insertSection('Temp');
      await DatabaseService.instance.deleteSection(id);
      final rows = await DatabaseService.instance.getAllSections();
      expect(rows.where((r) => r['id'] == id), isEmpty);
    });

    test('deleteSection also removes its items', () async {
      final secId = await DatabaseService.instance.insertSection('ToDelete');
      await DatabaseService.instance.insertItem('Doc', '/doc.pdf', 'pdf', secId);
      await DatabaseService.instance.deleteSection(secId);
      final items = await DatabaseService.instance.getItemsBySectionId(secId);
      expect(items, isEmpty);
    });
  });

  // ─── Items ────────────────────────────────────────────────────────────────

  group('DatabaseService - items', () {
    late int sectionId;

    setUp(() async {
      sectionId = await DatabaseService.instance.insertSection('TestSection');
    });

    test('insertItem returns a positive id', () async {
      final id = await DatabaseService.instance.insertItem('Invoice', '/inv.pdf', 'pdf', sectionId);
      expect(id, greaterThan(0));
    });

    test('getItemsBySectionId returns inserted items', () async {
      await DatabaseService.instance.insertItem('A', '/a.pdf', 'pdf', sectionId);
      await DatabaseService.instance.insertItem('B', '/b.docx', 'docx', sectionId);
      final items = await DatabaseService.instance.getItemsBySectionId(sectionId);
      expect(items.length, 2);
    });

    test('getItemsBySectionId does not return items from other sections', () async {
      final other = await DatabaseService.instance.insertSection('Other');
      await DatabaseService.instance.insertItem('X', '/x.pdf', 'pdf', other);
      final items = await DatabaseService.instance.getItemsBySectionId(sectionId);
      expect(items, isEmpty);
    });

    test('updateItemName renames the item', () async {
      final id = await DatabaseService.instance.insertItem('Old', '/f.pdf', 'pdf', sectionId);
      await DatabaseService.instance.updateItemName(id, 'New');
      final items = await DatabaseService.instance.getItemsBySectionId(sectionId);
      expect(items.first['name'], 'New');
    });

    test('deleteItem removes the item', () async {
      final id = await DatabaseService.instance.insertItem('Del', '/d.pdf', 'pdf', sectionId);
      await DatabaseService.instance.deleteItem(id);
      final items = await DatabaseService.instance.getItemsBySectionId(sectionId);
      expect(items.where((r) => r['id'] == id), isEmpty);
    });

    test('updateItemOcr saves ocr fields', () async {
      final id = await DatabaseService.instance.insertItem('Scan', '/s.jpg', 'jpg', sectionId);
      await DatabaseService.instance.updateItemOcr(id, ocrText: 'Hello World', ocrLang: 'en');
      final rows = await DatabaseService.db.query('items', where: 'id = ?', whereArgs: [id]);
      expect(rows.first['ocrText'], 'Hello World');
      expect(rows.first['ocrLang'], 'en');
      expect(rows.first['ocrHasText'], 1);
    });

    test('getItemsMissingOcr returns items with null or empty ocrText', () async {
      await DatabaseService.instance.insertItem('NoOcr', '/n.jpg', 'jpg', sectionId);
      final id2 = await DatabaseService.instance.insertItem('WithOcr', '/w.jpg', 'jpg', sectionId);
      await DatabaseService.instance.updateItemOcr(id2, ocrText: 'text');
      final missing = await DatabaseService.instance.getItemsMissingOcr();
      expect(missing.any((r) => r['name'] == 'NoOcr'), isTrue);
      expect(missing.any((r) => r['name'] == 'WithOcr'), isFalse);
    });

    test('getDocumentCountBySection returns correct count', () async {
      await DatabaseService.instance.insertItem('A', '/a.pdf', 'pdf', sectionId);
      await DatabaseService.instance.insertItem('B', '/b.pdf', 'pdf', sectionId);
      final count = await DatabaseService.instance.getDocumentCountBySection(sectionId);
      expect(count, 2);
    });
  });

  // ─── Search ───────────────────────────────────────────────────────────────

  group('DatabaseService - search', () {
    late int sectionId;

    setUp(() async {
      sectionId = await DatabaseService.instance.insertSection('SearchSection');
      await DatabaseService.instance.insertItem('Invoice Jan', '/inv.pdf', 'pdf', sectionId);
      final id2 = await DatabaseService.instance.insertItem('Report', '/rep.pdf', 'pdf', sectionId);
      await DatabaseService.instance.updateItemOcr(id2, ocrText: 'Invoice total 500');
    });

    test('searchByNameOrOcrInSection finds by name', () async {
      final results = await DatabaseService.instance.searchByNameOrOcrInSection('Invoice', sectionId);
      expect(results.any((r) => r['name'] == 'Invoice Jan'), isTrue);
    });

    test('searchByNameOrOcrInSection finds by OCR text', () async {
      final results = await DatabaseService.instance.searchByNameOrOcrInSection('total', sectionId);
      expect(results.any((r) => r['name'] == 'Report'), isTrue);
    });

    test('searchByNameOrOcrInSection returns empty for no match', () async {
      final results = await DatabaseService.instance.searchByNameOrOcrInSection('zzz_nomatch', sectionId);
      expect(results, isEmpty);
    });

    test('searchByNameOrOcrInSection does not cross section boundaries', () async {
      final other = await DatabaseService.instance.insertSection('OtherSection');
      await DatabaseService.instance.insertItem('Invoice Other', '/o.pdf', 'pdf', other);
      final results = await DatabaseService.instance.searchByNameOrOcrInSection('Invoice', sectionId);
      expect(results.any((r) => r['name'] == 'Invoice Other'), isFalse);
    });
  });

  // ─── Analytics ────────────────────────────────────────────────────────────

  group('DatabaseService - getStorageAnalytics', () {
    test('returns correct totalFiles and totalSections', () async {
      final sec = await DatabaseService.instance.insertSection('A');
      await DatabaseService.instance.insertItem('F1', '/f1.pdf', 'pdf', sec);
      await DatabaseService.instance.insertItem('F2', '/f2.pdf', 'pdf', sec);

      final analytics = await DatabaseService.instance.getStorageAnalytics();
      expect(analytics['totalSections'], greaterThanOrEqualTo(1));
      expect(analytics['totalFiles'], greaterThanOrEqualTo(2));
    });

    test('returns fileTypeCount map', () async {
      final sec = await DatabaseService.instance.insertSection('B');
      await DatabaseService.instance.insertItem('X', '/x.pdf', 'pdf', sec);
      await DatabaseService.instance.insertItem('Y', '/y.jpg', 'jpg', sec);

      final analytics = await DatabaseService.instance.getStorageAnalytics();
      final count = analytics['fileTypeCount'] as Map<String, int>;
      expect(count.containsKey('pdf'), isTrue);
      expect(count.containsKey('jpg'), isTrue);
    });

    test('returns dailyUsage list with 7 entries', () async {
      final analytics = await DatabaseService.instance.getStorageAnalytics();
      final daily = analytics['dailyUsage'] as List;
      expect(daily.length, 7);
    });
  });
}
