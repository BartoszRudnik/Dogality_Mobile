import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:flutter/material.dart';

class QuizSessionDetailsMatchTile extends StatelessWidget {
  const QuizSessionDetailsMatchTile({required this.match, super.key});

  final QuizMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rankColor = match.rank == 2 ? Colors.grey[400] : (match.rank == 3 ? Colors.brown[400] : Colors.grey[100]);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () => _navigateToBreed(context, match),
        leading: CircleAvatar(
          backgroundColor: rankColor,
          radius: 22,
          child: Text(
            '#${match.rank}',
            style: TextStyle(
              color: match.rank <= 3 ? Colors.white : Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          match.breed.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${match.percentage.toStringAsFixed(0)}%',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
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
