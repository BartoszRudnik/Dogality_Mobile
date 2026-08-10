import 'package:flutter/material.dart';

class MyDogsEmptyView extends StatelessWidget {
  const MyDogsEmptyView({
    required this.isSaving,
    required this.onAddDog,
    super.key,
  });

  final bool isSaving;
  final VoidCallback onAddDog;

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
              'Start a routine your dog can enjoy.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Add your dog for a personalised daily plan, progress tracking and small wins worth celebrating.',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (isSaving)
              const CircularProgressIndicator()
            else
              FilledButton.icon(
                onPressed: onAddDog,
                icon: const Icon(Icons.add),
                label: const Text('Add my dog'),
              ),
            const SizedBox(height: 12),
            Text(
              'Your first dog and starter plan are free.',
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
