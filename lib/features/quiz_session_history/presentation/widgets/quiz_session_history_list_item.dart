import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/page/quiz_session_details_page.dart';
import 'package:dogality/l10n/l10n.dart';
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
    final locale = Localizations.localeOf(context).toLanguageTag();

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
      onDismissed: (_) async {
        final historyCubit = context.read<QuizSessionHistoryCubit>();
        final wasDeleted = await historyCubit.deleteSession(session.id);

        if (!context.mounted || !wasDeleted) return;

        sl<AnalyticsService>()
            .logHistoryResultDeleted(topBreedId: topMatch.breed.id)
            .ignore();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.historyQuizDeleted),
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: context.l10n.historyUndo,
              onPressed: () async {
                final wasRestored = await historyCubit.restoreSession(session);
                if (wasRestored) {
                  sl<AnalyticsService>()
                      .logHistoryResultRestored(topBreedId: topMatch.breed.id)
                      .ignore();
                }
              },
            ),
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
            sl<AnalyticsService>()
                .logQuizHistorySessionOpened(topBreedId: topMatch.breed.id)
                .ignore();
            Navigator.of(context)
                .push(
                  MaterialPageRoute<void>(
                    builder: (context) => QuizSessionDetailsPage(
                      sessionId: session.id,
                    ),
                    settings: const RouteSettings(
                      name: 'QuizSessionDetailsPage',
                    ),
                  ),
                )
                .ignore();
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Hero(
                  tag: 'history_breed_${session.id}',
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    backgroundImage: NetworkImage(
                      topMatch.breed.imageUrlEndpoint,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topMatch.breed.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: theme.colorScheme.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat.yMMMd(
                              locale,
                            ).format(session.completedAt),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getMatchColor(topMatch.percentage, theme),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${NumberFormat.decimalPattern(locale).format(topMatch.percentage)}%',
                    style: theme.textTheme.labelMedium?.copyWith(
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
