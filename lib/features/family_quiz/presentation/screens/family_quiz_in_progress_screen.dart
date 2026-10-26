import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/family_quiz/presentation/constants/family_quiz_question_sets.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyQuizInProgressScreen extends HookWidget {
  const FamilyQuizInProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final swiperController = useMemoized(CardSwiperController.new);
    final isSavingAnswer = useState(false);
    final contentLocale = context.select<LocaleCubit, String>(
      (cubit) => cubit.contentLanguageCode,
    );
    final localizedQuestionsFuture = useMemoized(
      () => loadLocalizedQuizQuestions(contentLocale),
      [contentLocale],
    );

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: localizedQuestionsFuture,
      builder: (context, questionsSnapshot) {
        if (!questionsSnapshot.hasData) {
          return const Scaffold(
            body: DogalityContent(
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final localizedQuestions = questionsSnapshot.requireData;

        return BlocBuilder<FamilyQuizSessionCubit, FamilyQuizSessionState>(
          builder: (context, state) {
            if (state is! FamilyQuizSessionInProgress) {
              return const Scaffold(
                body: DogalityContent(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              );
            }

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, result) async {
                if (didPop || !context.mounted) return;

                final shouldLeave = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(context.l10n.familyQuizLeaveTitle),
                    content: Text(context.l10n.familyQuizLeaveDescription),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: Text(context.l10n.familyQuizStay),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        child: Text(context.l10n.familyQuizLeave),
                      ),
                    ],
                  ),
                );

                if (shouldLeave == true && context.mounted) {
                  await context.read<FamilyQuizSessionCubit>().leaveSession();
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                }
              },
              child: Scaffold(
                appBar: AppBar(
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  title: Text(context.l10n.familyQuizTitle),
                ),
                body: DogalityContent(
                  child: SafeArea(
                    child: Column(
                      children: [
                        QuizHeader(
                          progress:
                              (state.currentQuestionIndex + 1) /
                              state.totalQuestions,
                          currentIndex: state.currentQuestionIndex,
                          quizQuestionsLength: state.totalQuestions,
                        ),
                        Expanded(
                          child: CardSwiper(
                            isDisabled: true,
                            controller: swiperController,
                            cardsCount: state.totalQuestions,
                            initialIndex: state.currentQuestionIndex,
                            padding: const EdgeInsets.all(8),
                            cardBuilder: (context, index, _, _) {
                              final questionId = state.questionIds[index];
                              final question = localizedQuestions.firstWhere(
                                (item) => item['id'] == questionId,
                              );

                              return Column(
                                children: [
                                  if (index == 0 ||
                                      (!isFamilyQuizHouseholdQuestion(
                                            questionId,
                                          ) &&
                                          isFamilyQuizHouseholdQuestion(
                                            state.questionIds[index - 1],
                                          )))
                                    _QuestionSectionLabel(
                                      isHousehold:
                                          isFamilyQuizHouseholdQuestion(
                                            questionId,
                                          ),
                                    ),
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        AbsorbPointer(
                                          absorbing: isSavingAnswer.value,
                                          child: QuestionCard(
                                            title: question['title'] as String,
                                            type: question['type'] as String,
                                            options:
                                                List<Map<String, dynamic>>.from(
                                                  question['options']
                                                      as List<dynamic>,
                                                ).map((option) {
                                                  return QuizOption(
                                                    label:
                                                        option['label']
                                                            as String,
                                                    value:
                                                        option['value']
                                                            as Object,
                                                    icon:
                                                        option['icon']
                                                            as IconData?,
                                                  );
                                                }).toList(),
                                            onAnswerSelected: (value) async {
                                              if (isSavingAnswer.value) return;
                                              isSavingAnswer.value = true;
                                              final familyQuizCubit = context
                                                  .read<
                                                    FamilyQuizSessionCubit
                                                  >();

                                              await HapticFeedback.lightImpact();

                                              final isLastQuestion =
                                                  state.isLastQuestion;
                                              final wasSaved =
                                                  await familyQuizCubit
                                                      .answerQuestion(
                                                        questionId:
                                                            question['id']
                                                                as String,
                                                        answer: value,
                                                      );

                                              if (!context.mounted) return;
                                              if (!wasSaved) {
                                                isSavingAnswer.value = false;
                                                return;
                                              }
                                              if (!isLastQuestion) {
                                                isSavingAnswer.value = false;
                                                swiperController.swipe(
                                                  CardSwiperDirection.right,
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                        if (isSavingAnswer.value)
                                          const Positioned.fill(
                                            child: _SavingAnswerOverlay(),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                            isLoop: false,
                            allowedSwipeDirection:
                                const AllowedSwipeDirection.only(
                                  right: true,
                                ),
                          ),
                        ),
                        if (state.currentQuestionIndex > 0)
                          TextButton.icon(
                            onPressed: () {
                              swiperController.undo();
                              context.read<FamilyQuizSessionCubit>().goBack();
                            },
                            icon: const Icon(Icons.undo_rounded, size: 18),
                            label: Text(
                              context.l10n.familyQuizPreviousQuestion,
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                          ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SavingAnswerOverlay extends StatelessWidget {
  const _SavingAnswerOverlay();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black38,
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(context.l10n.familyQuizSavingAnswer),
          ],
        ),
      ),
    ),
  );
}

class _QuestionSectionLabel extends StatelessWidget {
  const _QuestionSectionLabel({required this.isHousehold});

  final bool isHousehold;

  @override
  Widget build(BuildContext context) {
    final label = isHousehold
        ? context.l10n.familyQuizSharedHomeDetails
        : context.l10n.familyQuizPersonalPreferences;
    final description = isHousehold
        ? context.l10n.familyQuizSharedHomeDetailsDescription
        : context.l10n.familyQuizPersonalPreferencesDescription;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
