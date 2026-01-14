import 'package:flutter/material.dart';

class QuizSessionHistoryEmptyView extends StatelessWidget {
  const QuizSessionHistoryEmptyView({super.key});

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
              'Jeszcze nie zrobiłeś quizu!',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Rozwiąż quiz, aby poznać swoją idealną rasę.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                // Tutaj logika powrotu do quizu
                // Jeśli HistoryPage jest otwarte jako modal/nowy ekran:
                Navigator.of(context).pop();
                // Jeśli jest w BottomBarze, można użyć Cubita nawigacji
              },
              icon: const Icon(Icons.pets),
              label: const Text('Zacznij Quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
