import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plan')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_month, size: 48, color: AppColors.textSecondary),
            SizedBox(height: 16),
            Text(
              'Reading plans',
              style: TextStyle(color: AppColors.gold, fontFamily: kSerif, fontSize: 18),
            ),
            SizedBox(height: 4),
            Text(
              'Coming soon',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
