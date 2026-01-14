import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_details_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';

class QuizSessionDetailsPage extends HookWidget {
  const QuizSessionDetailsPage({
    required this.sessionId,
    super.key,
  });
  final String sessionId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizSessionDetailsCubit>(
      create: (context) => sl<QuizSessionDetailsCubit>()..loadSession(sessionId).ignore(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Quiz Results')),
        body: BlocBuilder<QuizSessionDetailsCubit, QuizSessionDetailsState>(
          builder: (context, state) {
            if (state is QuizSessionDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is QuizSessionDetailsError) {
              return Center(child: Text(state.message));
            } else if (state is QuizSessionDetailsLoaded) {
              return _SessionContent(session: state.session);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _SessionContent extends StatelessWidget {
  const _SessionContent({required this.session});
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
                _WinnerCard(match: topMatch),
              ],
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return _MatchTile(match: otherMatches[index]);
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

class _WinnerCard extends StatelessWidget {
  const _WinnerCard({required this.match});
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
                '${match.percentage.toStringAsFixed(0)}% COMPATIBILITY',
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

class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.match});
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
    ),
  ).ignore();
}
