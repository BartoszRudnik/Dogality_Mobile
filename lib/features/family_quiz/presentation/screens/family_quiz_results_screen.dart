import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizResultsScreen extends StatelessWidget {
  const FamilyQuizResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FamilyQuizSessionCubit, FamilyQuizSessionState>(
      builder: (context, state) {
        if (state is! FamilyQuizSessionCompleted) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const Text('Family SoulMutts'),
              centerTitle: true,
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Analyzing your family answers…',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        final result = state.result;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: const Text('Your Family SoulMutts'),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${result.participantCount} family members · ${result.matches.length} matches found',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ...result.matches.asMap().entries.map((entry) {
                final index = entry.key;
                final match = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child:
                      _FamilyBreedResultCard(
                            match: match,
                            rank: index + 1,
                          )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: (50 * index).ms)
                          .slideX(
                            begin: 0.2,
                            end: 0,
                            duration: 400.ms,
                            curve: Curves.easeOutQuad,
                          ),
                );
              }),
              if (result.conflicts.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Family Preferences That Differ',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...result.conflicts.map(
                  (conflict) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ConflictTile(conflict: conflict),
                  ),
                ),
              ],
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: () async {
                  final navigator = Navigator.of(context);

                  await context.read<FamilyQuizSessionCubit>().leaveSession();
                  if (context.mounted) {
                    navigator.popUntil((route) => route.isFirst);
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Start a New Family Quiz'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class _FamilyBreedResultCard extends StatelessWidget {
  const _FamilyBreedResultCard({
    required this.match,
    required this.rank,
  });

  final FamilyQuizBreedMatch match;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isTopMatch = rank == 1;

    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final titleColor = isDark ? AppColors.textDarkPrimary : AppColors.secondary;
    final tagBg = AppColors.primary.withValues(alpha: 0.15);
    final tagText = isDark ? AppColors.primary : const Color(0xFF009E91);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: isTopMatch ? Border.all(color: AppColors.primary, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: tagBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isTopMatch ? '#1 Best Match' : '#$rank Match',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: tagText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${match.matchPercentage}%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              match.breedName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 10),
            if (match.strengths.isNotEmpty) ...[
              ...match.strengths
                  .take(3)
                  .map(
                    (strength) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              strength,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
            if (match.warnings.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...match.warnings
                  .take(2)
                  .map(
                    (warning) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Icon(
                              Icons.info_rounded,
                              size: 16,
                              color: isDark ? Colors.orange[200] : Colors.orange[800],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              warning,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark ? Colors.orange[200] : Colors.orange[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConflictTile extends StatelessWidget {
  const _ConflictTile({required this.conflict});

  final FamilyQuizConflict conflict;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark.withValues(alpha: 0.9) : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.orange.withValues(alpha: 0.25) : Colors.orange.shade200,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.groups_rounded,
            color: isDark ? Colors.orange[200] : Colors.orange[800],
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _buildConflictText(conflict),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _buildConflictText(FamilyQuizConflict conflict) {
    return '${conflict.title}: ${conflict.description}';
  }
}
