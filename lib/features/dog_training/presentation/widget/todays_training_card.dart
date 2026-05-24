import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:flutter/material.dart';

class TodaysTrainingCard extends StatelessWidget {
  const TodaysTrainingCard({
    required this.plan,
    required this.isCompleted,
    required this.onTap,
    super.key,
  });

  final TrainingPlan plan;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Theme.of(context).colorScheme.primaryContainer,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${plan.emoji} ${plan.title}'),
            const SizedBox(height: 8),
            Text('${plan.durationMinutes} min · ${plan.difficulty}'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onTap,
              child: Text(isCompleted ? 'Repeat Session' : 'Start Today’s Training'),
            ),
          ],
        ),
      ),
    );
  }
}
