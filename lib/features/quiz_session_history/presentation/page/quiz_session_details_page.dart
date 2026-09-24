import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_details_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/screen/quiz_session_details_screen.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class QuizSessionDetailsPage extends HookWidget {
  const QuizSessionDetailsPage({
    required this.sessionId,
    super.key,
  });
  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider<QuizSessionDetailsCubit>(
      key: ValueKey('quiz-details-$sessionId-$languageCode'),
      create: (context) =>
          sl<QuizSessionDetailsCubit>()..loadSession(sessionId).ignore(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.quizHistoryResultsTitle),
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
        body: BlocBuilder<QuizSessionDetailsCubit, QuizSessionDetailsState>(
          builder: (context, state) {
            if (state is QuizSessionDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is QuizSessionDetailsError) {
              return Center(
                child: Text(localizedErrorMessage(context, state.message)),
              );
            } else if (state is QuizSessionDetailsLoaded) {
              return QuizSessionDetailsScreen(session: state.session);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
