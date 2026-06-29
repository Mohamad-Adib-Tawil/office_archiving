import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/models/section.dart';

void main() {
  group('Section', () {
    final section = Section(id: 1, name: 'HR Docs', coverPath: '/covers/hr.jpg');
    final noCover = Section(id: 2, name: 'Finance');

    test('toMap includes all fields', () {
      final map = section.toMap();
      expect(map['id'], 1);
      expect(map['name'], 'HR Docs');
      expect(map['coverPath'], '/covers/hr.jpg');
    });

    test('fromMap round-trips toMap', () {
      final restored = Section.fromMap(section.toMap());
      expect(restored.id, section.id);
      expect(restored.name, section.name);
      expect(restored.coverPath, section.coverPath);
    });

    test('fromMap handles missing coverPath key', () {
      final map = {'id': 3, 'name': 'Legal'};
      final s = Section.fromMap(map);
      expect(s.coverPath, isNull);
    });

    test('fromMap handles null coverPath value', () {
      final map = {'id': 3, 'name': 'Legal', 'coverPath': null};
      final s = Section.fromMap(map);
      expect(s.coverPath, isNull);
    });

    test('toJson / fromJson round-trip', () {
      final restored = Section.fromJson(section.toJson());
      expect(restored.id, section.id);
      expect(restored.name, section.name);
      expect(restored.coverPath, section.coverPath);
    });

    test('copyWith name', () {
      final copy = section.copyWith(name: 'Renamed');
      expect(copy.name, 'Renamed');
      expect(copy.id, section.id);
      expect(copy.coverPath, section.coverPath);
    });

    test('copyWith coverPath to null keeps existing value (?? pattern limitation)', () {
      // Section.copyWith uses `coverPath ?? this.coverPath`, so passing null
      // cannot clear the cover — the existing value is preserved.
      final copy = section.copyWith(coverPath: null);
      expect(copy.coverPath, section.coverPath);
    });

    test('copyWith no args returns equivalent', () {
      final copy = section.copyWith();
      expect(copy.id, section.id);
      expect(copy.name, section.name);
    });

    test('equality ignores coverPath (id + name only)', () {
      // Section.== only checks id + name per the implementation
      final withDifferentCover = Section(id: 1, name: 'HR Docs', coverPath: '/other.jpg');
      expect(section, withDifferentCover);
    });

    test('Section without cover has null coverPath', () {
      expect(noCover.coverPath, isNull);
    });
  });
}
