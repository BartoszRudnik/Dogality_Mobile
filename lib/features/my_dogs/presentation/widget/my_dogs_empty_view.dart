import 'package:flutter/material.dart';

class MyDogsEmptyView extends StatelessWidget {
  const MyDogsEmptyView({
    required this.isSaving,
    super.key,
  });

  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🐾', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              'Meet your future dog.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Add your current dog or one\nyou're considering.",
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (isSaving) const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
