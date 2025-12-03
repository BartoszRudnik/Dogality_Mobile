import 'package:flutter/material.dart';

class SettingsPageSectionHeader extends StatelessWidget {
  const SettingsPageSectionHeader({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.grey[400] : Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
