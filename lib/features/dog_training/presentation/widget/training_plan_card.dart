import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class TrainingPlanCard extends StatelessWidget {
  const TrainingPlanCard({
    required this.plan,
    required this.completedSessionIds,
    required this.hasPremiumAccess,
    required this.onTap,
    required this.onLockedTap,
    this.isPreview = false,
    super.key,
  });

  final TrainingPlan plan;
  final List<String> completedSessionIds;
  final bool hasPremiumAccess;
  final VoidCallback onTap;
  final VoidCallback onLockedTap;
  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    final completed = plan.sessions
        .where((s) => completedSessionIds.contains(s.id))
        .length;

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
        child: Row(
          children: [
            Text(
              plan.emoji,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!plan.isFree && !hasPremiumAccess) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        child: Text(
                          context.l10n.trainingPremium,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(plan.title),
                  const SizedBox(height: 8),
                  Text(
                    (isLocked && completed == 0) || isPreview
                        ? context.l10n.trainingRoutinePreview(
                            plan.sessions.length,
                          )
                        : context.l10n.trainingRoutineLength(
                            plan.sessions.length,
                          ),
                  ),
                  if (completed > 0 || (!isLocked && !isPreview)) ...[
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.trainingSessionsCompleted(
                        completed,
                        plan.sessions.length,
                      ),
                    ),
                  ],
                  if (isLocked && plan.sessions.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.trainingNextGoal(plan.sessions.first.title),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (isLocked)
              const Icon(Icons.lock_outline)
            else
              const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
