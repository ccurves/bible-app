import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bible_repository.dart';
import '../../state/reading_location.dart';
import '../../theme/app_theme.dart';
import '../shell/root_shell.dart';
import 'highlight_providers.dart';

class HighlightsScreen extends ConsumerWidget {
  const HighlightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(highlightsListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Highlights')),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const _Empty('Long-press a verse to highlight it.');
          }
          final names = ref.watch(bookNamesProvider(items.first.translation))
              .maybeWhen(data: (m) => m, orElse: () => const <String, String>{});
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final h = items[i];
              final book = names[h.bookCode] ?? h.bookCode;
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: const Icon(Icons.text_fields, color: AppColors.gold),
                title: Text(
                  '$book ${h.chapter}:${h.verse}',
                  style: AppText.reference,
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    h.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                trailing: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: h.color.withValues(alpha: 1),
                    shape: BoxShape.circle,
                  ),
                ),
                onTap: () {
                  ref.read(readingLocationProvider.notifier).state =
                      ReadingLocation(
                    translation: h.translation,
                    bookCode: h.bookCode,
                    chapter: h.chapter,
                  );
                  openReader(context);
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(message,
            style: const TextStyle(color: AppColors.textSecondary)),
      );
}
