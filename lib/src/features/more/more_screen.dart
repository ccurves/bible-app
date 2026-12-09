import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <_MoreItem>[
      const _MoreItem(Icons.history, 'Reading history', '/history'),
      const _MoreItem(Icons.edit_note, 'Notes', '/notes'),
      const _MoreItem(Icons.bookmark_border, 'Bookmarks', '/bookmarks'),
      const _MoreItem(Icons.format_color_fill, 'Highlights', '/highlights'),
      const _MoreItem(Icons.search, 'Search', '/search'),
      const _MoreItem(Icons.list_alt, 'Abbreviation', '/abbreviation'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final it = items[i];
          return ListTile(
            leading: Icon(it.icon, color: AppColors.gold),
            title: Text(
              it.label,
              style: const TextStyle(
                fontFamily: kSerif,
                fontSize: 18,
                color: AppColors.textPrimary,
              ),
            ),
            trailing: const Icon(Icons.chevron_right,
                color: AppColors.textSecondary),
            onTap: () => context.push(it.route),
          );
        },
      ),
    );
  }
}

class _MoreItem {
  const _MoreItem(this.icon, this.label, this.route);
  final IconData icon;
  final String label;
  final String route;
}
