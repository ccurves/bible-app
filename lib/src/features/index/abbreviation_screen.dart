import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bible_repository.dart';
import '../../state/reading_location.dart';
import '../../theme/app_theme.dart';

/// Lists every book with its three-letter code, grouped by testament.
class AbbreviationScreen extends ConsumerWidget {
  const AbbreviationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translation = ref.watch(readingLocationProvider).translation;
    final booksAsync = ref.watch(booksProvider(translation));
    return Scaffold(
      appBar: AppBar(title: const Text('Abbreviation')),
      body: booksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (books) => ListView.separated(
          itemCount: books.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final b = books[i];
            return ListTile(
              title: Text(
                b.name,
                style: const TextStyle(
                  fontFamily: kSerif,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              trailing: Text(
                b.code,
                style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
