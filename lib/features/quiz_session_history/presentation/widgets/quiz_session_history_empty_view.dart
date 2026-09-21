import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class QuizSessionHistoryEmptyView extends StatelessWidget {
  const QuizSessionHistoryEmptyView({
    required this.onItemTapped,
    super.key,
  });

  final void Function(int index) onItemTapped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final emptyIconColor = isDark ? Colors.grey[800] : Colors.grey[300];
    final emptyTitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final emptySubtitleColor = isDark ? Colors.grey[600] : Colors.grey[400];

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: emptyIconColor,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.quizHistoryEmptyTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                color: emptyTitleColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.quizHistoryEmptyDescription,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: emptySubtitleColor,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                onItemTapped(0);
              },
              icon: const Icon(Icons.pets),
              label: Text(context.l10n.quizHistoryStartQuiz),
            ),
          ],
        ),
      ),
    );
  }
}
