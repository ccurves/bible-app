import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Simple back-button screen used for features not yet built (Notes, History).
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            const Text(
              'Coming soon',
              style: TextStyle(color: AppColors.gold, fontFamily: kSerif),
            ),
          ],
        ),
      ),
    );
  }
}
