import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_breed_result_tile.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_conflict_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizResultsScreen extends StatelessWidget {
  const FamilyQuizResultsScreen({
    super.key,
  });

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
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: ElevatedButton(
              onPressed: () async {
                final navigator = Navigator.of(context);

                await context.read<FamilyQuizSessionCubit>().leaveSession();

                if (context.mounted) {
                  navigator.popUntil((route) => route.isFirst);
                }
              },
              style: ElevatedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Start a New Family Quiz'),
            ),
          ),
          body: FamilyQuizResultsBody(result: result),
        );
      },
    );
  }
}

class FamilyQuizResultsBody extends StatelessWidget {
  const FamilyQuizResultsBody({
    required this.result,
    super.key,
  });

  final FamilyQuizResult result;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        Text(
          '${result.participantCount} family members · ${result.matches.length} matches found',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[500],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ...result.matches.asMap().entries.map(
          (entry) {
            final index = entry.key;
            final match = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child:
                  FamilyQuizBreedResultCard(
                        match: match,
                        rank: index + 1,
                      )
                      .animate()
                      .fadeIn(
                        duration: 400.ms,
                        delay: (50 * index).ms,
                      )
                      .slideX(
                        begin: 0.2,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutQuad,
                      ),
            );
          },
        ),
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
              child: FamilyQuizConflictTile(
                conflict: conflict,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
