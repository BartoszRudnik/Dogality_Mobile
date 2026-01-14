import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/widgets/quiz_session_history_empty_view.dart';
import 'package:dogality/features/quiz_session_history/presentation/widgets/quiz_session_history_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QuizSessionHistoryScreen extends StatelessWidget {
  const QuizSessionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizSessionHistoryCubit, QuizSessionHistoryState>(
      builder: (context, state) {
        if (state is QuizSessionHistoryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is QuizSessionHistoryEmpty) {
          return const QuizSessionHistoryEmptyView();
        }

        if (state is QuizSessionHistoryLoaded) {
          return QuizSessionHistoryListView(sessions: state.quizSessions);
        }

        if (state is QuizSessionHistoryError) {
          return Center(child: Text(state.message));
        }

        return const SizedBox.shrink();
      },
    );
  }
}
