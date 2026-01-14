import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/presentation/widgets/quiz_session_details_match_tile.dart';
import 'package:dogality/features/quiz_session_history/presentation/widgets/quiz_session_details_winner_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class QuizSessionDetailsScreen extends StatelessWidget {
  const QuizSessionDetailsScreen({required this.session, super.key});

  final QuizSession session;

  @override
  Widget build(BuildContext context) {
    final matches = session.matches;
    final topMatch = matches.first;
    final otherMatches = matches.skip(1).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Quiz date ${DateFormat.yMMMd().format(session.completedAt)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                QuizSessionDetailsWinnerCard(match: topMatch),
              ],
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return QuizSessionDetailsMatchTile(match: otherMatches[index]);
              },
              childCount: otherMatches.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}
