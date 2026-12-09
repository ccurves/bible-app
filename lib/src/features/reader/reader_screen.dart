import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/bible_repository.dart';
import '../../models/verse.dart';
import '../../state/reading_location.dart';
import '../../theme/app_theme.dart';
import '../bookmarks/bookmark_providers.dart';
import '../highlights/highlight_providers.dart';

final _chapterProvider =
    FutureProvider.family<List<Verse>, (String, String, int)>((ref, key) async {
  final (translation, book, chapter) = key;
  return ref.read(bibleRepositoryProvider).chapter(translation, book, chapter);
});

final _chapterCountProvider =
    FutureProvider.family<int, (String, String)>((ref, key) async {
  final (translation, book) = key;
  return ref.read(bibleRepositoryProvider).chapterCount(translation, book);
});

/// The Bible tab. Reads whatever chapter [readingLocationProvider] points at.
class ReaderScreen extends ConsumerWidget {
  const ReaderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = ref.watch(readingLocationProvider);
    final versesAsync = ref.watch(
      _chapterProvider((loc.translation, loc.bookCode, loc.chapter)),
    );
    final maxChapterAsync =
        ref.watch(_chapterCountProvider((loc.translation, loc.bookCode)));
    final bookName = ref.watch(bookNamesProvider(loc.translation)).maybeWhen(
          data: (names) => names[loc.bookCode] ?? loc.bookCode,
          orElse: () => loc.bookCode,
        );
    final maxChapter = maxChapterAsync.maybeWhen(data: (m) => m, orElse: () => 0);

    void goTo(int chapter) => ref.read(readingLocationProvider.notifier).state =
        loc.copyWith(chapter: chapter);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Index',
          onPressed: () => context.push('/index'),
        ),
        title: GestureDetector(
          onTap: () => context.push('/index'),
          child: Text('$bookName ${loc.chapter}'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            tooltip: 'Bookmarks',
            onPressed: () => context.push('/bookmarks'),
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'More',
            onPressed: () => context.push('/more'),
          ),
        ],
      ),
      body: Stack(
        children: [
          versesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Failed to load: $e')),
            data: (verses) {
              if (verses.isEmpty) {
                return const Center(child: Text('Chapter not available.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 96),
                itemCount: verses.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 20),
                      child: Text(
                        '$bookName ${loc.chapter}',
                        style: const TextStyle(
                          fontFamily: kSerif,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                    );
                  }
                  return _VerseTile(verse: verses[i - 1]);
                },
              );
            },
          ),
          // Floating previous / next controls.
          Positioned(
            left: 16,
            bottom: 16,
            child: _RoundButton(
              icon: Icons.chevron_left,
              enabled: loc.chapter > 1,
              onTap: () => goTo(loc.chapter - 1),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: _RoundButton(
              icon: Icons.chevron_right,
              enabled: maxChapter != 0 && loc.chapter < maxChapter,
              onTap: () => goTo(loc.chapter + 1),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.3,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0.85),
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.divider),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: AppColors.textPrimary, size: 24),
          ),
        ),
      ),
    );
  }
}

class _VerseTile extends ConsumerWidget {
  const _VerseTile({required this.verse});
  final Verse verse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlightAsync = ref.watch(highlightForVerseProvider(verse));
    final color = highlightAsync.maybeWhen(data: (c) => c, orElse: () => null);

    return InkWell(
      onLongPress: () => _showVerseActions(context, ref, verse),
      child: Container(
        color: color,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 19,
              height: 1.75,
              color: AppColors.textPrimary,
            ),
            children: [
              TextSpan(
                text: '${verse.verse} ',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              TextSpan(text: verse.text),
            ],
          ),
        ),
      ),
    );
  }

  void _showVerseActions(BuildContext context, WidgetRef ref, Verse v) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.bookmark_add_outlined),
              title: const Text('Bookmark'),
              onTap: () {
                ref.read(bookmarkActionsProvider).add(v);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.format_color_fill),
              title: const Text('Highlight'),
              onTap: () async {
                Navigator.of(context).pop();
                final color = await _pickColor(context);
                if (color != null) {
                  await ref.read(highlightActionsProvider).set(v, color);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.format_color_reset),
              title: const Text('Clear highlight'),
              onTap: () {
                ref.read(highlightActionsProvider).clear(v);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<Color?> _pickColor(BuildContext context) {
    const swatches = <Color>[
      Color(0x66FFEB3B),
      Color(0x66A5D6A7),
      Color(0x6690CAF9),
      Color(0x66F48FB1),
      Color(0x66FFAB91),
    ];
    return showModalBottomSheet<Color>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 12,
            children: [
              for (final c in swatches)
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(c),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
