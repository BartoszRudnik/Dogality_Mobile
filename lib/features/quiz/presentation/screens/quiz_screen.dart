import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/page/scanning_rade_page.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:dogality/features/results/presentation/page/results_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class QuizScreen extends HookWidget {
  const QuizScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final swiperController = useMemoized(CardSwiperController.new);
    useEffect(
      () =>
          () => swiperController.dispose().ignore(),
      [swiperController],
    );
    final canLeaveQuiz = useState(false);
    final isTransitioning = useState(false);
    final currentQuestionIndex = context.select<QuizCubit, int>(
      (cubit) => cubit.state.currentIndex,
    );
    final l10n = context.l10n;
    final contentLocale = context.select<LocaleCubit, String>(
      (cubit) => cubit.contentLanguageCode,
    );
    final localizedQuestionsFuture = useMemoized(
      () => loadLocalizedQuizQuestions(contentLocale),
      [contentLocale],
    );

    useEffect(
      () {
        final question = quizQuestions[currentQuestionIndex];
        context
            .read<QuizCubit>()
            .logQuestionViewed(
              questionId: question['id'] as String,
              questionNumber: currentQuestionIndex + 1,
            )
            .ignore();
        return null;
      },
      [currentQuestionIndex],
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

        return BlocConsumer<QuizCubit, QuizState>(
          listener: (context, state) async {
            if (state.isCompleted) {
              final userAnswers = state.userAnswers;
              context.read<QuizCubit>().resetQuiz();

              await Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (context) => ResultsPage(userAnswers: userAnswers),
                  settings: const RouteSettings(name: 'ResultsPage'),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == QuizStatus.analyzing) {
              return const ScanningRadarPage();
            }

            return PopScope(
              canPop: canLeaveQuiz.value,
              onPopInvokedWithResult: (didPop, _) async {
                if (didPop) {
                  context.read<QuizCubit>().logQuizAbandoned().ignore();
                  return;
                }

                final shouldLeave = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(l10n.quizLeaveTitle),
                    content: Text(l10n.quizLeaveDescription),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: Text(l10n.quizKeepGoing),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        child: Text(l10n.quizLeave),
                      ),
                    ],
                  ),
                );

                if (shouldLeave == true && context.mounted) {
                  canLeaveQuiz.value = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  });
                }
              },
              child: Scaffold(
                appBar: AppBar(
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  title: Text(l10n.quizTitle),
                ),
                body: DogalityContent(
                  child: SafeArea(
                    child: Column(
                      children: [
                        QuizHeader(
                          progress:
                              (state.currentIndex + 1) /
                              localizedQuestions.length,
                          currentIndex: state.currentIndex,
                          quizQuestionsLength: localizedQuestions.length,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                          child: Row(
                            children: [
                              if (const [
                                0,
                                4,
                                9,
                              ].contains(state.currentIndex)) ...[
                                Dogi(
                                  mood: state.currentIndex == 9
                                      ? DogiMood.thinking
                                      : DogiMood.curious,
                                  screen: 'solo_quiz',
                                  contextName: 'profile',
                                  size: 48,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Text(
                                  l10n.dogiProfileProgress(
                                    localizedQuestions
                                        .where(
                                          (question) =>
                                              state.userAnswers.containsKey(
                                                question['id'],
                                              ),
                                        )
                                        .length,
                                    localizedQuestions.length,
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: IgnorePointer(
                            ignoring: isTransitioning.value,
                            child: CardSwiper(
                              isDisabled: true,
                              controller: swiperController,
                              initialIndex: state.currentIndex,
                              cardsCount: localizedQuestions.length,
                              padding: const EdgeInsets.all(8),
                              cardBuilder: (context, index, _, _) {
                                final question = localizedQuestions[index];

                                return QuestionCard(
                                  title: question['title'] as String,
                                  type: question['type'] as String,
                                  options:
                                      List<Map<String, dynamic>>.from(
                                            question['options']
                                                as List<dynamic>,
                                          )
                                          .map(
                                            (option) => QuizOption(
                                              label: option['label'] as String,
                                              value: option['value'] as Object,
                                              icon: option['icon'] as IconData?,
                                            ),
                                          )
                                          .toList(),
                                  onAnswerSelected: (value) async {
                                    final quizCubit = context.read<QuizCubit>();
                                    if (isTransitioning.value ||
                                        quizCubit.isClosed ||
                                        quizCubit.state.isCompleted ||
                                        quizCubit.state.currentIndex != index) {
                                      return;
                                    }
                                    // Set synchronously: queued taps can arrive
                                    // before IgnorePointer has rebuilt.
                                    isTransitioning.value = true;
                                    HapticFeedback.lightImpact().ignore();

                                    await quizCubit.selectAnswer(
                                      questionId: question['id'] as String,
                                      answer: value,
                                    );

                                    if (context.mounted &&
                                        index < localizedQuestions.length - 1) {
                                      swiperController.swipe(
                                        CardSwiperDirection.right,
                                      );
                                    }
                                  },
                                );
                              },
                              isLoop: false,
                              onSwipe: (_, _, _) {
                                // The swiper updates its own index after this
                                // callback. Wait for the new front card to render
                                // before accepting another answer or going back.
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (context.mounted) {
                                    isTransitioning.value = false;
                                  }
                                });
                                return true;
                              },
                              allowedSwipeDirection:
                                  const AllowedSwipeDirection.only(
                                    right: true,
                                  ),
                            ),
                          ),
                        ),
                        if (state.currentIndex > 0)
                          TextButton.icon(
                            onPressed: isTransitioning.value
                                ? null
                                : () {
                                    if (isTransitioning.value) return;
                                    context.read<QuizCubit>().goBack();
                                    swiperController.moveTo(
                                      context
                                          .read<QuizCubit>()
                                          .state
                                          .currentIndex,
                                    );
                                  },
                            icon: const Icon(Icons.undo_rounded, size: 18),
                            label: Text(l10n.quizPreviousQuestion),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                          ),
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
