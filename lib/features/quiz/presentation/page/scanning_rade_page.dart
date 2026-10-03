import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Matching feedback; its minimum visibility is controlled by the results flow.
class ScanningRadarPage extends StatelessWidget {
  const ScanningRadarPage({
    super.key,
    this.messages,
    this.preferences = const [],
  });

  final List<String>? messages;
  final List<String> preferences;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Dogi(
              mood: DogiMood.searching,
              screen: 'matching',
              contextName: 'match_generation',
              size: 220,
            ),
            const SizedBox(height: 24),
            if (preferences.isNotEmpty) ...[
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: preferences
                    .take(3)
                    .map(
                      (label) => Chip(label: Text(label)),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              context.l10n.dogiSearching,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              messages?.isNotEmpty == true
                  ? messages!.first
                  : context.l10n.dogiSearchingDetail,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            const SizedBox(width: 96, child: LinearProgressIndicator()),
          ],
        ),
      ),
    ),
  );
}
