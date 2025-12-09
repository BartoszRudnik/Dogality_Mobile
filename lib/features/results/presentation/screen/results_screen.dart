import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/results/presentation/widgets/breed_result_card.dart';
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
      body: BlocBuilder<ResultsCubit, ResultsState>(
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
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.matches.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final match = state.matches[index];

                return BreedResultCard(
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
                    );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
