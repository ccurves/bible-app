import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class BibleDb {
  BibleDb._(this._db);

  final Database _db;
  Database get db => _db;

  static Future<BibleDb> open() async {
    final Database db;
    if (kIsWeb) {
      // In the browser, use SQLite compiled to WebAssembly, persisted to
      // IndexedDB. No filesystem path is involved.
      final factory = databaseFactoryFfiWeb;
      db = await factory.openDatabase(
        'bible.db',
        options: OpenDatabaseOptions(version: 1, onCreate: _create),
      );
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final path = p.join(dir.path, 'bible.db');
      db = await openDatabase(
        path,
        version: 1,
        onCreate: _create,
      );
    }
    return BibleDb._(db);
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE translations (
        id TEXT PRIMARY KEY,
        abbrev TEXT NOT NULL,
        name TEXT NOT NULL,
        language TEXT NOT NULL,
        license TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE books (
        translation_id TEXT NOT NULL,
        code TEXT NOT NULL,
        name TEXT NOT NULL,
        book_order INTEGER NOT NULL,
        testament TEXT NOT NULL,
        PRIMARY KEY (translation_id, code),
        FOREIGN KEY (translation_id) REFERENCES translations(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE verses (
        translation TEXT NOT NULL,
        book_code TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        text TEXT NOT NULL,
        PRIMARY KEY (translation, book_code, chapter, verse)
      );
    ''');

    await db.execute('CREATE INDEX idx_verses_lookup ON verses(translation, book_code, chapter);');

    // FTS5 virtual table mirrors verse text for fast, stemmed search.
    // Some devices' bundled SQLite is built without the FTS5 module; in that
    // case we skip it and search falls back to LIKE (see BibleRepository).
    try {
      await db.execute('''
        CREATE VIRTUAL TABLE verses_fts USING fts5(
          text,
          translation UNINDEXED,
          book_code UNINDEXED,
          chapter UNINDEXED,
          verse UNINDEXED,
          tokenize = 'porter unicode61'
        );
      ''');
    } catch (_) {
      // FTS5 unavailable on this platform — search degrades to LIKE.
    }

    await db.execute('''
      CREATE TABLE bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        translation TEXT NOT NULL,
        book_code TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE highlights (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        translation TEXT NOT NULL,
        book_code TEXT NOT NULL,
        chapter INTEGER NOT NULL,
        verse INTEGER NOT NULL,
        color INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        UNIQUE (translation, book_code, chapter, verse)
      );
    ''');
  }

  bool? _hasFts;

  /// Whether the full-text-search virtual table exists (FTS5 was available).
  Future<bool> hasFts() async {
    return _hasFts ??= (await _db.rawQuery(
      "SELECT 1 FROM sqlite_master WHERE type='table' AND name='verses_fts'",
    ))
        .isNotEmpty;
  }

  Future<void> close() => _db.close();
}
