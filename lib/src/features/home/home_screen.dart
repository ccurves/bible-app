import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/bible_repository.dart';
import '../../state/reading_location.dart';
import '../../theme/app_theme.dart';
import '../shell/root_shell.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = ref.watch(readingLocationProvider);
    final bookName = ref.watch(bookNamesProvider(loc.translation)).maybeWhen(
          data: (names) => names[loc.bookCode] ?? loc.bookCode,
          orElse: () => loc.bookCode,
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bible'),
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontFamily: kSerif,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.gold,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _ContinueCard(
            reference: '$bookName ${loc.chapter}',
            onTap: () => openReader(context),
          ),
          const SizedBox(height: 24),
          const Text(
            'Quick access',
            style: TextStyle(
              fontFamily: kSerif,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              _QuickTile(
                icon: Icons.menu_book,
                label: 'Read',
                onTap: () => openReader(context),
              ),
              _QuickTile(
                icon: Icons.grid_view,
                label: 'Index',
                onTap: () => context.push('/index'),
              ),
              _QuickTile(
                icon: Icons.bookmark_border,
                label: 'Bookmarks',
                onTap: () => context.push('/bookmarks'),
              ),
              _QuickTile(
                icon: Icons.format_color_fill,
                label: 'Highlights',
                onTap: () => context.push('/highlights'),
              ),
              _QuickTile(
                icon: Icons.search,
                label: 'Search',
                onTap: () => context.push('/search'),
              ),
              _QuickTile(
                icon: Icons.history,
                label: 'History',
                onTap: () => context.push('/history'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.reference, required this.onTap});
  final String reference;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Continue reading',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      reference,
                      style: const TextStyle(
                        fontFamily: kSerif,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, color: AppColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 22),
              const SizedBox(width: 12),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: kSerif,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
