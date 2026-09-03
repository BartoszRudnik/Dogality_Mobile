import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class SessionCompletionSheetScoreUpdate extends StatelessWidget {
  const SessionCompletionSheetScoreUpdate({
    required this.scoreKey,
    required this.newScore,
    super.key,
  });

  final String scoreKey;
  final int newScore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meta = switch (scoreKey) {
      'leash' => ('🦮', l10n.trainingScoreLeash),
      'recall' => ('📣', l10n.trainingScoreRecall),
      'focus' => ('👁', l10n.trainingScoreFocus),
      'calm' => ('😌', l10n.trainingScoreCalm),
      'impulse' => ('🧠', l10n.trainingScoreImpulse),
      _ => ('📊', l10n.trainingScoreBehavior),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(meta.$1, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              l10n.trainingScoreValue(meta.$2, newScore),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: newScore / 100,
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation(Color(0xFF00B4AB)),
          ),
        ),
      ],
    );
  }
}
