import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/presentation/cubit/training_session_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TrainingSessionScreen extends StatelessWidget {
  const TrainingSessionScreen({
    required this.title,
    required this.session,
    required this.planCategory,
    super.key,
  });

  final String title;
  final TrainingSession session;
  final String planCategory;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: BlocBuilder<TrainingSessionCubit, TrainingSessionState>(
        builder: (context, state) {
          final progress = (state.currentStepIndex + 1) / state.session.steps.length;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step ${state.currentStepIndex + 1} of ${state.session.steps.length}',
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 24),
                  Text(
                    state.session.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.currentStep,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  if (state.session.tip.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Theme.of(context).cardColor,
                      ),
                      child: Text(
                        '💡 ${state.session.tip}',
                      ),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state.isCompleting
                          ? null
                          : () async {
                              if (state.isLastStep) {
                                await context.read<TrainingSessionCubit>().finish(planCategory);
                                if (context.mounted) Navigator.of(context).pop(true);
                              } else {
                                await context.read<TrainingSessionCubit>().nextStep();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        state.isLastStep ? 'Complete Session' : 'Got it, next step',
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
