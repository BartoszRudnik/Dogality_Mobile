import 'package:flutter/material.dart';

class QuizSessionHistoryEmptyView extends StatelessWidget {
  const QuizSessionHistoryEmptyView({required this.onItemTapped, super.key});

  final void Function(int index) onItemTapped;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              'You have no quiz history yet',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Take some quizzes to see your history here!',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                onItemTapped(0);
              },
              icon: const Icon(Icons.pets),
              label: const Text('Start Quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
