import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class QuizSessionDetailsWinnerCard extends StatelessWidget {
  const QuizSessionDetailsWinnerCard({required this.match, super.key});

  final QuizMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => _navigateToBreed(context, match),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.emoji_events, size: 40, color: Colors.amber),
            const SizedBox(height: 12),
            Hero(
              tag: 'history_breed_detail_${match.breed.id}',
              child: CircleAvatar(
                radius: 60,
                backgroundImage: NetworkImage(match.breed.imageUrlEndpoint),
                backgroundColor: theme.colorScheme.surface,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              match.breed.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                context.l10n.historyCompatibility(
                  match.percentage.toStringAsFixed(0),
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _navigateToBreed(BuildContext context, QuizMatch match) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => BreedDetailsPage(
        breed: match.breed,
        matchPercentage: match.percentage,
        heroTag: 'history_breed_detail_${match.breed.id}',
      ),
      settings: const RouteSettings(name: 'BreedDetailsPage'),
    ),
  ).ignore();
}
