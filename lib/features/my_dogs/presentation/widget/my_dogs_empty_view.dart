import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/l10n/l10n.dart';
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Dogi(
              mood: DogiMood.idle,
              screen: 'my_dogs',
              contextName: 'dogs_empty',
              size: 140,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.myDogsEmptyTitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.myDogsEmptyDescription,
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
                label: Text(context.l10n.myDogsAdd),
              ),
            const SizedBox(height: 12),
            Text(
              context.l10n.myDogsFirstDogFree,
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
