import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class DogDetailsEmptyTrainingState extends StatelessWidget {
  const DogDetailsEmptyTrainingState({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(context.l10n.trainingNoPlans),
    );
  }
}
