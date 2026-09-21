import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_entry_screen.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_in_progress_screen.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_lobby_screen.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_results_screen.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_waiting_screen.dart';
import 'package:dogality/features/family_quiz/presentation/utils/family_quiz_error_localization.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizPage extends StatelessWidget {
  const FamilyQuizPage({
    super.key,
    this.prefilledSessionCode,
    this.autoOpenJoinDialog = false,
  });

  final String? prefilledSessionCode;
  final bool autoOpenJoinDialog;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FamilyQuizSessionCubit>(
      create: (_) => sl<FamilyQuizSessionCubit>(),
      child: BlocConsumer<FamilyQuizSessionCubit, FamilyQuizSessionState>(
        listenWhen: (_, current) =>
            current is FamilyQuizSessionError ||
            current is FamilyQuizSessionExpired,
        listener: (context, state) {
          if (state is FamilyQuizSessionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localizedFamilyQuizError(context, state.message)),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is FamilyQuizSessionExpired) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.familyQuizSessionExpired),
              ),
            );
          }
        },
        builder: (context, state) => switch (state) {
          FamilyQuizSessionIdle() => FamilyQuizEntryScreen(
            prefilledSessionCode: prefilledSessionCode,
            autoOpenJoinDialog: autoOpenJoinDialog,
          ),
          FamilyQuizSessionLoading() => const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          ),
          FamilyQuizSessionLobby() => const FamilyQuizLobbyScreen(),
          FamilyQuizSessionInProgress() => const FamilyQuizInProgressScreen(),
          FamilyQuizSessionWaitingForOthers() =>
            const FamilyQuizWaitingScreen(),
          FamilyQuizSessionAnalyzing() => const FamilyQuizWaitingScreen(),
          FamilyQuizSessionCompleted() => const FamilyQuizResultsScreen(),
          FamilyQuizSessionExpired() => const FamilyQuizEntryScreen(),
          FamilyQuizSessionError() => const FamilyQuizEntryScreen(),
        },
      ),
    );
  }
}
