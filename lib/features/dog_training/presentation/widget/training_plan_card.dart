import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:flutter/material.dart';

class TrainingPlanCard extends StatelessWidget {
  const TrainingPlanCard({
    required this.plan,
    required this.completedSessionIds,
    required this.onTap,
    required this.onLockedTap,
    super.key,
  });

  final TrainingPlan plan;
  final List<String> completedSessionIds;
  final VoidCallback onTap;
  final VoidCallback onLockedTap;

  @override
  Widget build(BuildContext context) {
    final completed = plan.sessions.where((s) => completedSessionIds.contains(s.id)).length;

    final isLocked = !plan.isFree;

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
            Text(plan.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plan.title),
                  const SizedBox(height: 4),
                  Text('$completed/${plan.sessions.length} sessions completed'),
                ],
              ),
            ),
            if (isLocked) const Icon(Icons.lock_outline) else const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
