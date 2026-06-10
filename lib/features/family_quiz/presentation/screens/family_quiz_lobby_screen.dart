import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_in_progress_screen.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_results_screen.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_participant_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizLobbyScreen extends StatelessWidget {
  const FamilyQuizLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FamilyQuizSessionCubit, FamilyQuizSessionState>(
      listenWhen: (_, current) =>
          current is FamilyQuizSessionInProgress ||
          current is FamilyQuizSessionCompleted ||
          current is FamilyQuizSessionExpired ||
          current is FamilyQuizSessionError,
      listener: (context, state) async {
        if (state is FamilyQuizSessionInProgress) {
          await Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: context.read<FamilyQuizSessionCubit>(),
                child: const FamilyQuizInProgressScreen(),
              ),
            ),
          );
        } else if (state is FamilyQuizSessionCompleted) {
          await Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: context.read<FamilyQuizSessionCubit>(),
                child: const FamilyQuizResultsScreen(),
              ),
            ),
          );
        } else if (state is FamilyQuizSessionExpired) {
          Navigator.of(context)
            ..pop()
            ..pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Session expired.')),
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
        if (state is! FamilyQuizSessionLobby) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = state.session;
        final isHost = state.role == FamilyQuizSessionRole.host;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Waiting Room'),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Kod sesji
                  _SessionCodeCard(code: session.code),
                  const SizedBox(height: 28),
                  Text(
                    'Participants (${session.participants.length})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: session.participants.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final participant = session.participants[index];
                        return FamilyQuizParticipantTile(
                          participant: participant,
                          isMe: participant.id == state.participantId,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isHost) ...[
                    FilledButton(
                      onPressed: state.canStartQuiz ? () => context.read<FamilyQuizSessionCubit>().startMyQuiz() : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "I'm ready — start my quiz",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Others can join and start whenever they're ready.",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    FilledButton(
                      onPressed: () => context.read<FamilyQuizSessionCubit>().startMyQuiz(),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Start my quiz',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SessionCodeCard extends StatelessWidget {
  const _SessionCodeCard({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Share this code with your family',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                code,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () async {
                  final scaffoldMessenger = ScaffoldMessenger.of(context);

                  await Clipboard.setData(ClipboardData(text: code));
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('Code copied!')),
                  );
                },
                icon: const Icon(Icons.copy_rounded),
                color: AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
