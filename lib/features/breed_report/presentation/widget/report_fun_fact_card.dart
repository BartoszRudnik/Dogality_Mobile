import 'package:flutter/material.dart';

class ReportFunFactCard extends StatelessWidget {
  const ReportFunFactCard({
    required this.funFact,
    required this.goldColor,
    super.key,
  });

  final String funFact;
  final Color goldColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: goldColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: goldColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: goldColor, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Did You Know?',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.orange[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  funFact,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.orange[900],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
