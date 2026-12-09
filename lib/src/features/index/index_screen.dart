import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/bible_repository.dart';
import '../../models/verse.dart';
import '../../state/reading_location.dart';
import '../../theme/app_theme.dart';
import '../shell/root_shell.dart';

final _chapterCountProvider =
    FutureProvider.family<int, (String, String)>((ref, key) async {
  final (translation, book) = key;
  return ref.read(bibleRepositoryProvider).chapterCount(translation, book);
});

final _verseCountProvider =
    FutureProvider.family<int, (String, String, int)>((ref, key) async {
  final (translation, book, chapter) = key;
  final verses =
      await ref.read(bibleRepositoryProvider).chapter(translation, book, chapter);
  return verses.length;
});

class IndexScreen extends ConsumerStatefulWidget {
  const IndexScreen({super.key});

  @override
  ConsumerState<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends ConsumerState<IndexScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  String _testament = 'OT';
  String _search = '';
  String? _book; // selected book code
  int? _chapter; // selected chapter

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _tab.addListener(() {
      if (!_tab.indexIsChanging) setState(() {});
    });
    final loc = ref.read(readingLocationProvider);
    _book = loc.bookCode;
    _chapter = loc.chapter;
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = ref.watch(readingLocationProvider);
    final translation = loc.translation;
    final booksAsync = ref.watch(booksProvider(translation));
    final bookName = booksAsync.maybeWhen(
      data: (books) {
        for (final b in books) {
          if (b.code == _book) return b.name;
        }
        return 'Index';
      },
      orElse: () => 'Index',
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_tab.index == 0 ? 'Index' : bookName),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz),
            color: AppColors.surface,
            onSelected: (v) => context.push('/$v'),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'history', child: Text('History')),
              PopupMenuItem(value: 'notes', child: Text('Notes')),
              PopupMenuItem(value: 'bookmarks', child: Text('Bookmarks')),
              PopupMenuItem(value: 'highlights', child: Text('Highlights')),
              PopupMenuItem(value: 'abbreviation', child: Text('Abbreviation')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          onTap: (_) => setState(() {}),
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(
            fontFamily: kSerif,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          tabs: const [
            Tab(text: 'Books'),
            Tab(text: 'Chapters'),
            Tab(text: 'Verses'),
          ],
        ),
      ),
      body: booksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load: $e')),
        data: (books) => TabBarView(
          controller: _tab,
          children: [
            _booksTab(books),
            _chaptersTab(translation),
            _versesTab(translation),
          ],
        ),
      ),
      bottomNavigationBar: _testamentBar(),
    );
  }

  Widget _booksTab(List<Book> books) {
    final filtered = books
        .where((b) => b.testament == _testament)
        .where((b) => _search.isEmpty ||
            b.name.toLowerCase().contains(_search.toLowerCase()))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search',
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              prefixIcon:
                  const Icon(Icons.search, color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final b = filtered[i];
              final selected = b.code == _book;
              return ListTile(
                title: Text(
                  b.name,
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontSize: 19,
                    color:
                        selected ? AppColors.gold : AppColors.textPrimary,
                  ),
                ),
                onTap: () {
                  setState(() {
                    _book = b.code;
                    _chapter = 1;
                    _tab.animateTo(1);
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _chaptersTab(String translation) {
    if (_book == null) {
      return const _Hint('Pick a book first.');
    }
    final countAsync = ref.watch(_chapterCountProvider((translation, _book!)));
    return countAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (count) => _numberGrid(
        count: count,
        selected: _chapter,
        onTap: (n) {
          setState(() {
            _chapter = n;
            _tab.animateTo(2);
          });
        },
      ),
    );
  }

  Widget _versesTab(String translation) {
    if (_book == null || _chapter == null) {
      return const _Hint('Pick a chapter first.');
    }
    final countAsync =
        ref.watch(_verseCountProvider((translation, _book!, _chapter!)));
    return countAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (count) => _numberGrid(
        count: count,
        selected: null,
        onTap: (_) => _openAt(translation),
      ),
    );
  }

  void _openAt(String translation) {
    ref.read(readingLocationProvider.notifier).state = ReadingLocation(
      translation: translation,
      bookCode: _book!,
      chapter: _chapter!,
    );
    openReader(context);
  }

  Widget _numberGrid({
    required int count,
    required int? selected,
    required void Function(int) onTap,
  }) {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        childAspectRatio: 1,
      ),
      itemCount: count,
      itemBuilder: (context, i) {
        final n = i + 1;
        final isSel = n == selected;
        return InkWell(
          onTap: () => onTap(n),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.divider),
            ),
            alignment: Alignment.center,
            child: Text(
              '$n',
              style: TextStyle(
                fontFamily: kSerif,
                fontSize: 20,
                color: isSel ? AppColors.gold : AppColors.textPrimary,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _testamentBar() {
    Widget half(String label, String value) {
      final selected = _testament == value;
      return Expanded(
        child: InkWell(
          onTap: () {
            setState(() {
              _testament = value;
              _tab.animateTo(0);
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kSerif,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.gold : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            half('Old\nTestament', 'OT'),
            Container(width: 1, height: 36, color: AppColors.divider),
            half('New\nTestament', 'NT'),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(text,
            style: const TextStyle(color: AppColors.textSecondary)),
      );
}
