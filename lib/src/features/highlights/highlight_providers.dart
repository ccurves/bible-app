import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import '../../data/bible_repository.dart';
import '../../models/verse.dart';

class HighlightRecord {
  HighlightRecord({
    required this.translation,
    required this.bookCode,
    required this.chapter,
    required this.verse,
    required this.text,
    required this.color,
  });

  final String translation;
  final String bookCode;
  final int chapter;
  final int verse;
  final String text;
  final Color color;
}

/// All highlighted verses, newest first, joined with their text for display.
final highlightsListProvider =
    FutureProvider<List<HighlightRecord>>((ref) async {
  final db = await ref.watch(bibleDbProvider.future);
  final rows = await db.db.rawQuery('''
    SELECT h.translation, h.book_code, h.chapter, h.verse, h.color, v.text
    FROM highlights h
    JOIN verses v
      ON v.translation = h.translation AND v.book_code = h.book_code
     AND v.chapter = h.chapter AND v.verse = h.verse
    ORDER BY h.created_at DESC
  ''');
  return rows
      .map((r) => HighlightRecord(
            translation: r['translation']! as String,
            bookCode: r['book_code']! as String,
            chapter: r['chapter']! as int,
            verse: r['verse']! as int,
            text: r['text']! as String,
            color: Color(r['color']! as int),
          ))
      .toList();
});

final highlightForVerseProvider =
    FutureProvider.family<Color?, Verse>((ref, v) async {
  final db = await ref.watch(bibleDbProvider.future);
  final rows = await db.db.query(
    'highlights',
    columns: ['color'],
    where: 'translation = ? AND book_code = ? AND chapter = ? AND verse = ?',
    whereArgs: [v.translation, v.bookCode, v.chapter, v.verse],
    limit: 1,
  );
  if (rows.isEmpty) return null;
  return Color(rows.first['color']! as int);
});

final highlightActionsProvider = Provider<HighlightActions>((ref) {
  return HighlightActions(ref);
});

class HighlightActions {
  HighlightActions(this._ref);
  final Ref _ref;

  Future<void> set(Verse v, Color color) async {
    final db = await _ref.read(bibleDbProvider.future);
    await db.db.insert(
      'highlights',
      {
        'translation': v.translation,
        'book_code': v.bookCode,
        'chapter': v.chapter,
        'verse': v.verse,
        'color': color.value,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _ref.invalidate(highlightForVerseProvider(v));
    _ref.invalidate(highlightsListProvider);
  }

  Future<void> clear(Verse v) async {
    final db = await _ref.read(bibleDbProvider.future);
    await db.db.delete(
      'highlights',
      where: 'translation = ? AND book_code = ? AND chapter = ? AND verse = ?',
      whereArgs: [v.translation, v.bookCode, v.chapter, v.verse],
    );
    _ref.invalidate(highlightForVerseProvider(v));
    _ref.invalidate(highlightsListProvider);
  }
}
