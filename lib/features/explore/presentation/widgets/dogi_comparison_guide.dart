import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Reserves the same space through selection so breed cards stay under the finger.
class DogiComparisonGuide extends StatelessWidget {
  const DogiComparisonGuide({required this.selectedCount, super.key});

  final int selectedCount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Dogi(
          mood: DogiMood.curious,
          screen: 'explore',
          contextName: 'comparison_guide',
          size: 64,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: IndexedStack(
            index: selectedCount.clamp(0, 2),
            children:
                [
                      context.l10n.dogiCompare,
                      context.l10n.dogiCompareChooseSecond,
                      context.l10n.dogiCompareReady,
                    ]
                    .map(
                      (message) => Text(
                        message,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                    .toList(),
          ),
        ),
      ],
    ),
  );
}
