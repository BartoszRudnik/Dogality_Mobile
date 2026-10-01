import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class MatchScoreExplanation extends StatelessWidget {
  const MatchScoreExplanation({required this.hasTopScoreTie, super.key});

  final bool hasTopScoreTie;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      height: 1.35,
    );

    return Semantics(
      excludeSemantics: true,
      label: [
        context.l10n.resultsScoreExplanation,
        if (hasTopScoreTie) context.l10n.resultsTiedScoreExplanation,
      ].join(' '),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.resultsScoreExplanation, style: textStyle),
                if (hasTopScoreTie) ...[
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.resultsTiedScoreExplanation,
                    style: textStyle,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
