import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:dogality/features/dog_training/presentation/cubit/training_session_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/session_completion_sheet.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TrainingSessionScreen extends StatelessWidget {
  const TrainingSessionScreen({
    required this.title,
    required this.session,
    required this.planCategory,
    required this.planId,
    required this.isFree,
    required this.dog,
    this.isPreview = false,
    super.key,
  });

  final String title;
  final TrainingSession session;
  final String planCategory;
  final String planId;
  final bool isFree;
  final DogProfile dog;
  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return BlocListener<TrainingSessionCubit, TrainingSessionState>(
      listenWhen: (previous, current) =>
          (previous.lastCompletion != current.lastCompletion &&
              current.lastCompletion != null) ||
          (previous.errorMessage != current.errorMessage &&
              current.errorMessage != null),
      listener: (context, state) async {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.trainingSaveFailed),
              backgroundColor: AppColors.error,
            ),
          );
          context.read<TrainingSessionCubit>().clearError();
          return;
        }
        final completion = state.lastCompletion;
        if (completion == null) return;

        if (completion.xpGained > 0) {
          try {
            if (isFree && dog.completedSessionIds.isEmpty) {
              sl<AnalyticsService>()
                  .logFirstFreeSessionCompleted(
                    dogId: dog.id,
                    planId: planId,
                    sessionId: session.id,
                  )
                  .ignore();
            } else if (!isFree) {
              sl<AnalyticsService>()
                  .logPremiumSessionCompleted(
                    dogId: dog.id,
                    planId: planId,
                    sessionId: session.id,
                  )
                  .ignore();
            }
          } on Exception catch (_) {}
        }

        if (!context.mounted) return;

        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => SessionCompletionSheet(
            result: completion,
            dogName: dog.name,
          ),
        );

        if (!context.mounted) return;

        context.read<TrainingSessionCubit>().clearLastCompletion();
        Navigator.of(context).pop(true);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
        ),
        body: DogalityContent(
          child: BlocBuilder<TrainingSessionCubit, TrainingSessionState>(
            builder: (context, state) {
              final progress =
                  (state.currentStepIndex + 1) / state.session.steps.length;

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.trainingStepProgress(
                                  state.currentStepIndex + 1,
                                  state.session.steps.length,
                                ),
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(value: progress),
                              const SizedBox(height: 24),
                              Text(
                                state.session.title,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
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
                                  child: Text('💡 ${state.session.tip}'),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: state.isCompleting || state.isCompleted
                              ? null
                              : () async {
                                  if (state.isLastStep && isPreview) {
                                    Navigator.of(context).pop();
                                  } else if (state.isLastStep) {
                                    await context
                                        .read<TrainingSessionCubit>()
                                        .finish(planCategory, planId);
                                  } else {
                                    await context
                                        .read<TrainingSessionCubit>()
                                        .nextStep();
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primary,
                            disabledForegroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: state.isCompleting
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Flexible(
                                      child: Text(
                                        l10n.trainingSavingProgress,
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  state.isLastStep
                                      ? isPreview
                                            ? l10n.trainingFinishPreview
                                            : l10n.trainingCompleteSession
                                      : l10n.trainingNextStep,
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
        ),
      ),
    );
  }
}
