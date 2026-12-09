import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The chapter the reader (Bible tab) is currently showing.
@immutable
class ReadingLocation {
  const ReadingLocation({
    required this.translation,
    required this.bookCode,
    required this.chapter,
  });

  final String translation;
  final String bookCode;
  final int chapter;

  ReadingLocation copyWith({String? bookCode, int? chapter}) => ReadingLocation(
        translation: translation,
        bookCode: bookCode ?? this.bookCode,
        chapter: chapter ?? this.chapter,
      );
}

/// Shared across the app so the Bible tab, Index and list screens all agree on
/// what is being read. Defaults to Genesis 1 of the bundled KJV.
final readingLocationProvider = StateProvider<ReadingLocation>(
  (ref) => const ReadingLocation(
    translation: 'KJV',
    bookCode: 'GEN',
    chapter: 1,
  ),
);
