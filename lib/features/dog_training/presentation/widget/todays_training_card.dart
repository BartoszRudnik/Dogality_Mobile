import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:flutter/material.dart';

class TodaysTrainingCard extends StatelessWidget {
  const TodaysTrainingCard({
    required this.plan,
    required this.isCompleted,
    required this.onTap,
    required this.onLockedTap,
    required this.hasPremiumAccess,
    super.key,
  });

  final TrainingPlan plan;
  final bool isCompleted;
  final VoidCallback onTap;
  final VoidCallback onLockedTap;
  final bool hasPremiumAccess;

  @override
  Widget build(BuildContext context) {
    final isLocked = !plan.isFree && !hasPremiumAccess;

    return InkWell(
      onTap: isLocked ? onLockedTap : onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).cardColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${plan.emoji} ${plan.title}'),
            const SizedBox(height: 8),
            Text('${plan.durationMinutes} min · ${plan.difficulty}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: isLocked ? onLockedTap : onTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Text(isCompleted ? 'Repeat Session' : 'Start Today’s Training'),
                  if (isLocked) const Icon(Icons.lock_outline),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
