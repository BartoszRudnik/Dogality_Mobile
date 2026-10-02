import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi_message.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/utils/localized_match_explanation.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// A free explanation of existing scoring evidence, never an AI/purchase gate.
class DogiMatchExplanation extends StatelessWidget {
  const DogiMatchExplanation({required this.match, super.key});

  final MatchResult match;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.8,
    ),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              match.breed.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(context.l10n.reportPreviewYourMatch(match.matchPercentage)),
            const SizedBox(height: 16),
            DogiMessage(
              message: context.l10n.dogiExplanation,
              mood: DogiMood.curious,
              screen: 'match_explanation',
              contextName: 'scoring_evidence',
            ),
            if (match.matchReasons.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                context.l10n.reportPreviewWhyWorks,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...match.matchReasons
                  .take(3)
                  .map(
                    (reason) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(localizeMatchExplanation(context, reason)),
                    ),
                  ),
            ],
            if (match.warnings.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                context.l10n.reportPreviewWorthConsidering,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...match.warnings
                  .take(3)
                  .map(
                    (warning) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.info_outline),
                      title: Text(localizeMatchExplanation(context, warning)),
                    ),
                  ),
            ],
            const SizedBox(height: 12),
            Text(
              context.l10n.resultsScoreExplanation,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
