import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class QuizSessionHistoryListItem extends StatelessWidget {
  const QuizSessionHistoryListItem({
    required this.session,
    super.key,
  });
  final QuizSession session;

  @override
  Widget build(BuildContext context) {
    final topMatch = session.matches.first;
    final theme = Theme.of(context);

    return Dismissible(
      key: Key(session.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        context.read<QuizSessionHistoryCubit>().deleteSession(session.id).ignore();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Usunięto wpis z historii'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // TODO: Nawigacja do ekranu szczegółów sesji (Top 10)
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Avatar rasy
                Hero(
                  tag: 'history_breed_${session.id}',
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    backgroundImage: NetworkImage(topMatch.imageUrl),
                  ),
                ),
                const SizedBox(width: 16),

                // Teksty
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topMatch.breedName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 14, color: theme.colorScheme.secondary),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat.yMMMd('en_US').format(session.completedAt),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getMatchColor(topMatch.percentage, theme),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(topMatch.percentage * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getMatchColor(int percentage, ThemeData theme) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 70) return Colors.orange;
    return Colors.red;
  }
}
