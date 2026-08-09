import 'dart:async';

import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/results/presentation/page/report_preview_page.dart';
import 'package:dogality/features/results/presentation/widgets/breed_result_card.dart';
import 'package:dogality/features/results/presentation/widgets/report_preview_card.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Your SoulMutts',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocConsumer<ResultsCubit, ResultsState>(
        listenWhen: (previous, current) =>
            previous is! ResultsLoaded && current is ResultsLoaded,
        listener: (context, state) {
          if (state is ResultsLoaded && state.matches.isNotEmpty) {
            final topMatch = state.matches.first;
            context
                .read<ResultsCubit>()
                .logResultsViewed(
                  breedId: topMatch.breed.id,
                  matchPercentage: topMatch.matchPercentage,
                )
                .ignore();
          }
        },
        builder: (context, state) {
          if (state is ResultsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ResultsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            );
          } else if (state is ResultsLoaded) {
            if (state.matches.isEmpty) {
              return const Center(child: Text('No matches available yet.'));
            }

            final topMatch = state.matches.first;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                BreedResultCard(match: topMatch, rank: 1)
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideX(
                      begin: 0.2,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOutQuad,
                    ),
                const SizedBox(height: 10),
                const _TopMatchPlanConnector(),
                const SizedBox(height: 10),
                ReportPreviewCard(
                      match: topMatch,
                      onTap: () {
                        unawaited(
                          context.read<ResultsCubit>().logReportPreviewViewed(
                            breedId: topMatch.breed.id,
                            matchPercentage: topMatch.matchPercentage,
                          ),
                        );

                        unawaited(
                          Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => ReportPreviewPage(
                                match: topMatch,
                                userAnswers: state.userAnswers,
                              ),
                              settings: const RouteSettings(
                                name: 'ReportPreviewPage',
                              ),
                            ),
                          ),
                        );
                      },
                    )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 50.ms)
                    .slideX(
                      begin: 0.2,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOutQuad,
                    ),
                for (var index = 1; index < state.matches.length; index++) ...[
                  const SizedBox(height: 16),
                  BreedResultCard(
                        match: state.matches[index],
                        rank: index + 1,
                      )
                      .animate()
                      .fadeIn(
                        duration: 400.ms,
                        delay: (50 * (index + 1)).ms,
                      )
                      .slideX(
                        begin: 0.2,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutQuad,
                      ),
                ],
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _TopMatchPlanConnector extends StatelessWidget {
  const _TopMatchPlanConnector();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 4,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'NEXT FOR YOUR #1 MATCH',
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Divider(
            color: AppColors.primary,
            thickness: 1,
          ),
        ),
      ],
    );
  }
}
