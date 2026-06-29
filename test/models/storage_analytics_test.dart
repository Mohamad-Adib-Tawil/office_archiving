import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/models/storage_analytics.dart';

StorageAnalytics _make({required double bytes, int files = 0, int sections = 0}) {
  return StorageAnalytics(
    totalFiles: files,
    totalSections: sections,
    totalSizeBytes: bytes,
    fileTypeCount: {},
    fileTypeSizes: {},
    dailyUsage: [],
    mostAccessedFiles: [],
  );
}

void main() {
  group('StorageAnalytics.formattedTotalSize', () {
    test('bytes range (< 1 KB)', () {
      expect(_make(bytes: 0).formattedTotalSize, '0 B');
      expect(_make(bytes: 512).formattedTotalSize, '512 B');
      expect(_make(bytes: 1023).formattedTotalSize, '1023 B');
    });

    test('KB range (< 1 MB)', () {
      expect(_make(bytes: 1024).formattedTotalSize, '1.0 KB');
      expect(_make(bytes: 1536).formattedTotalSize, '1.5 KB');
      expect(_make(bytes: 1024 * 1023).formattedTotalSize, '1023.0 KB');
    });

    test('MB range (< 1 GB)', () {
      expect(_make(bytes: 1024 * 1024).formattedTotalSize, '1.0 MB');
      expect(_make(bytes: 1024 * 1024 * 10.5).formattedTotalSize, '10.5 MB');
    });

    test('GB range', () {
      expect(_make(bytes: 1024 * 1024 * 1024).formattedTotalSize, '1.0 GB');
      expect(_make(bytes: 1024 * 1024 * 1024 * 2.5).formattedTotalSize, '2.5 GB');
    });
  });

  group('StorageAnalytics.averageFilesPerSection', () {
    test('returns 0 when totalSections is 0', () {
      expect(_make(bytes: 0, files: 10, sections: 0).averageFilesPerSection, 0);
    });

    test('calculates correctly', () {
      expect(_make(bytes: 0, files: 9, sections: 3).averageFilesPerSection, 3.0);
      expect(_make(bytes: 0, files: 1, sections: 3).averageFilesPerSection, closeTo(0.333, 0.001));
    });

    test('returns 0 when both are 0', () {
      expect(_make(bytes: 0, files: 0, sections: 0).averageFilesPerSection, 0);
    });
  });
}
