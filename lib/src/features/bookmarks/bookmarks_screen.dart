import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bible_repository.dart';
import '../../state/reading_location.dart';
import '../../theme/app_theme.dart';
import '../shell/root_shell.dart';
import 'bookmark_providers.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: bookmarksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No bookmarks yet.',
                  style: TextStyle(color: AppColors.textSecondary)),
            );
          }
          final names = ref
              .watch(bookNamesProvider(items.first.translation))
              .maybeWhen(
                  data: (m) => m, orElse: () => const <String, String>{});
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final b = items[i];
              final bookName = names[b.bookCode] ?? b.bookCode;
              final preview = b.note ?? b.text;
              return Dismissible(
                key: ValueKey(b.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red.withValues(alpha: 0.25),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                onDismissed: (_) =>
                    ref.read(bookmarkActionsProvider).remove(b.id),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: const Icon(Icons.bookmark, color: AppColors.gold),
                  title: Text(
                    '$bookName ${b.chapter}:${b.verse}',
                    style: AppText.reference,
                  ),
                  subtitle: preview == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            preview,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.textSecondary),
                          ),
                        ),
                  onTap: () {
                    ref.read(readingLocationProvider.notifier).state =
                        ReadingLocation(
                      translation: b.translation,
                      bookCode: b.bookCode,
                      chapter: b.chapter,
                    );
                    openReader(context);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
