import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:flutter/material.dart';

class TodaysTrainingCard extends StatelessWidget {
  const TodaysTrainingCard({
    required this.plan,
    required this.isCompleted,
    required this.onTap,
    required this.onLockedTap,
    required this.hasPremiumAccess,
    this.isPreview = false,
    this.sessionTitle,
    this.day,
    super.key,
  });

  final TrainingPlan plan;
  final bool isCompleted;
  final VoidCallback onTap;
  final VoidCallback onLockedTap;
  final bool hasPremiumAccess;
  final bool isPreview;
  final String? sessionTitle;
  final int? day;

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
            Text(
              sessionTitle == null
                  ? '${plan.durationMinutes} min · ${plan.difficulty}'
                  : 'Day $day of ${plan.sessions.length} · $sessionTitle',
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: isLocked ? onLockedTap : onTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Text(
                    isPreview
                        ? 'Preview today’s routine'
                        : isCompleted
                        ? 'Repeat Session'
                        : 'Start Today’s Training',
                  ),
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
