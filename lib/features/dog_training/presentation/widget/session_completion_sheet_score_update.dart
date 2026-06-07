import 'package:flutter/material.dart';

class SessionCompletionSheetScoreUpdate extends StatelessWidget {
  const SessionCompletionSheetScoreUpdate({
    required this.scoreKey,
    required this.newScore,
    super.key,
  });

  final String scoreKey;
  final int newScore;

  static const _labels = {
    'leash': ('🦮', 'Leash Score'),
    'recall': ('📣', 'Recall Score'),
    'focus': ('👁', 'Focus Score'),
    'calm': ('😌', 'Calm Score'),
    'impulse': ('🧠', 'Impulse Control'),
  };

  @override
  Widget build(BuildContext context) {
    final meta = _labels[scoreKey] ?? ('📊', 'Behavior Score');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(meta.$1, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              '${meta.$2}  $newScore / 100',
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
