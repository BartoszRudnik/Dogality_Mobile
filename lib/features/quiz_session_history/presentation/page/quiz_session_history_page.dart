import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/screen/quiz_session_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class QuizSessionHistoryPage extends HookWidget {
  const QuizSessionHistoryPage({required this.onItemTapped, super.key});

  final void Function(int index) onItemTapped;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    useEffect(
      () {
        sl<AnalyticsService>().logQuizHistoryViewed().ignore();
        return null;
      },
      const [],
    );

    return BlocProvider(
      key: ValueKey('quiz-history-$languageCode'),
      create: (_) => sl<QuizSessionHistoryCubit>(),
      child: QuizSessionHistoryScreen(
        onItemTapped: onItemTapped,
      ),
    );
  }
}
