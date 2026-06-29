import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:office_archiving/services/sqlite_service.dart';

/// Initialize sqflite with the in-memory FFI factory. Call once in setUpAll.
void initTestDb() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// Open a fresh in-memory database with the full app schema applied.
Future<Database> openTestDatabase() async {
  final db = await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(version: 1),
  );

  await db.execute('''
    CREATE TABLE IF NOT EXISTS section (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      coverPath TEXT
    )
  ''');

  await db.execute('''
    CREATE TABLE IF NOT EXISTS items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      filePath TEXT NOT NULL,
      fileType TEXT NOT NULL,
      sectionId INTEGER NOT NULL,
      ocrText TEXT,
      ocrLang TEXT,
      ocrHasText INTEGER DEFAULT 0,
      ocrProcessedAt TEXT,
      createdAt TEXT,
      FOREIGN KEY(sectionId) REFERENCES section(id)
    )
  ''');

  await db.execute('CREATE INDEX IF NOT EXISTS idx_items_sectionId ON items(sectionId)');
  await db.execute('CREATE INDEX IF NOT EXISTS idx_items_name ON items(name)');

  // Point the singleton's static db field to our in-memory instance
  DatabaseService.db = db;

  return db;
}
