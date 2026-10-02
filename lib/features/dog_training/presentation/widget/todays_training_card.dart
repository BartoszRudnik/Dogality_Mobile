import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class TodaysTrainingCard extends StatelessWidget {
  const TodaysTrainingCard({
    required this.plan,
    required this.isCompleted,
    required this.onTap,
    required this.onLockedTap,
    required this.hasPremiumAccess,
    required this.completedDays,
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
  final int completedDays;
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
            Text(
              '${plan.emoji} ${plan.title}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              isCompleted
                  ? context.l10n.trainingPlanFinished
                  : sessionTitle == null
                  ? context.l10n.trainingPlanMeta(
                      plan.durationMinutes,
                      plan.difficulty,
                    )
                  : context.l10n.trainingDayOf(
                      day ?? 1,
                      plan.sessions.length,
                      sessionTitle ?? '',
                    ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: plan.sessions.isEmpty
                  ? 0
                  : completedDays / plan.sessions.length,
              minHeight: 6,
              borderRadius: BorderRadius.circular(99),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.trainingSessionsCompleted(
                completedDays,
                plan.sessions.length,
              ),
            ),
            if (isLocked) ...[
              const SizedBox(height: 10),
              Text(
                context.l10n.trainingUnlockRoutineDays(plan.sessions.length),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isLocked ? onLockedTap : onTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Text(
                        isLocked
                            ? context.l10n.trainingUnlockNextPlan
                            : isPreview
                            ? context.l10n.trainingPreviewRoutine
                            : isCompleted
                            ? context.l10n.trainingRepeatSession
                            : context.l10n.trainingStartToday,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (isLocked) const Icon(Icons.lock_outline),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
