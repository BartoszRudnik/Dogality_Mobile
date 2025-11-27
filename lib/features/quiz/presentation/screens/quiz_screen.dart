import 'package:dogality/core/constants/quiz_questions.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:dogality/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class QuizScreen extends HookWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CardSwiperController swiperController = useState(
      CardSwiperController(),
    ).value;

    return BlocProvider(
      create: (context) => QuizCubit(totalQuestions: quizQuestions.length),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: SafeArea(
          child: BlocConsumer<QuizCubit, QuizState>(
            listener: (context, state) {
              if (state.isCompleted) {
                // TODO: Nawigacja do ekranu wyników
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Quiz Completed! Calculating match..."),
                  ),
                );
                print("User Answers: ${state.userAnswers}");
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  QuizHeader(
                    progress:
                        (state.currentIndex + 1) / quizQuestions.length,
                    currentIndex: state.currentIndex,
                    quizQuestionsLength: quizQuestions.length,
                  ),
                  Expanded(
                    child: CardSwiper(
                      controller: swiperController,
                      cardsCount: quizQuestions.length,
                      numberOfCardsDisplayed: 3,
                      backCardOffset: const Offset(0, 40),
                      padding: const EdgeInsets.all(24.0),
                      cardBuilder:
                          (
                            context,
                            index,
                            percentThresholdX,
                            percentThresholdY,
                          ) {
                            final question = quizQuestions[index];

                            return QuestionCard(
                              title: question['title'],
                              type: question['type'],
                              options:
                                  List<Map<String, dynamic>>.from(
                                        question['options'],
                                      )
                                      .map(
                                        (option) => QuizOption(
                                          label: option['label'],
                                          value: option['value'],
                                          icon: option['icon'],
                                        ),
                                      )
                                      .toList(),
                              onAnswerSelected: (value) {
                                context.read<QuizCubit>().selectAnswer(
                                  questionId: question['id'],
                                  answer: value,
                                );

                                swiperController.swipe(
                                  CardSwiperDirection.right,
                                );
                              },
                            );
                          },

                      isLoop: false,
                      allowedSwipeDirection:
                          const AllowedSwipeDirection.only(
                            right: true,
                            left: false,
                            up: false,
                            down: false,
                          ),
                    ),
                  ),

                  if (state.currentIndex > 0)
                    TextButton.icon(
                      onPressed: () {
                        swiperController.undo();
                        context.read<QuizCubit>().goBack();
                      },
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: const Text("Previous Question"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey,
                      ),
                    ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
