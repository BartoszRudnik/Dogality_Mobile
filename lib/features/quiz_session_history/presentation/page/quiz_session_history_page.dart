import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/screen/quiz_session_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QuizSessionHistoryCubit>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz History'),
        ),
        body: const QuizSessionHistoryScreen(),
      ),
    );
  }
}
