import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class QuizPage extends HookWidget {
  const QuizPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizCubit>(
      create: (context) => sl<QuizCubit>(),
      child: HookBuilder(
        builder: (context) {
          useEffect(() {
            context.read<QuizCubit>().resetQuiz();

            return null;
          }, []);

          return const QuizScreen();
        },
      ),
    );
  }
}
