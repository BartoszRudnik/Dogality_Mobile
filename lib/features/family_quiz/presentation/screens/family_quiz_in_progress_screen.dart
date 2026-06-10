import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_waiting_screen.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class FamilyQuizInProgressScreen extends HookWidget {
  const FamilyQuizInProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final swiperController = useState(CardSwiperController()).value;

    return BlocConsumer<FamilyQuizSessionCubit, FamilyQuizSessionState>(
      listenWhen: (_, current) => current is FamilyQuizSessionWaitingForOthers || current is FamilyQuizSessionError,
      listener: (context, state) async {
        if (state is FamilyQuizSessionWaitingForOthers) {
          await Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: context.read<FamilyQuizSessionCubit>(),
                child: const FamilyQuizWaitingScreen(),
              ),
            ),
          );
        } else if (state is FamilyQuizSessionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is! FamilyQuizSessionInProgress) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            title: const Text('Family Quiz'),
          ),
          body: SafeArea(
            child: Column(
              children: [
                QuizHeader(
                  progress: (state.currentQuestionIndex + 1) / state.totalQuestions,
                  currentIndex: state.currentQuestionIndex,
                  quizQuestionsLength: state.totalQuestions,
                ),
                Expanded(
                  child: CardSwiper(
                    isDisabled: true,
                    controller: swiperController,
                    cardsCount: quizQuestions.length,
                    padding: const EdgeInsets.all(8),
                    cardBuilder: (context, index, _, _) {
                      final question = quizQuestions[index];

                      return QuestionCard(
                        title: question['title'] as String,
                        type: question['type'] as String,
                        options:
                            List<Map<String, dynamic>>.from(
                                  question['options'] as List<dynamic>,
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
                          final familyQuizCubit = context.read<FamilyQuizSessionCubit>();

                          await HapticFeedback.lightImpact();

                          await familyQuizCubit.answerQuestion(
                            questionId: question['id'] as String,
                            answer: value,
                          );

                          swiperController.swipe(
                            CardSwiperDirection.right,
                          );
                        },
                      );
                    },
                    isLoop: false,
                    allowedSwipeDirection: const AllowedSwipeDirection.only(right: true),
                  ),
                ),
                if (state.currentQuestionIndex > 0)
                  TextButton.icon(
                    onPressed: () {
                      swiperController.undo();
                      context.read<FamilyQuizSessionCubit>().goBack();
                    },
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: const Text('Previous Question'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
