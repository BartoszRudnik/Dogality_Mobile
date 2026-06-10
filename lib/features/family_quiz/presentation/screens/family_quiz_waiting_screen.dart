import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_results_screen.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_participant_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizWaitingScreen extends StatelessWidget {
  const FamilyQuizWaitingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FamilyQuizSessionCubit, FamilyQuizSessionState>(
      listenWhen: (_, current) =>
          current is FamilyQuizSessionCompleted ||
          current is FamilyQuizSessionExpired ||
          current is FamilyQuizSessionError,
      listener: (context, state) async {
        if (state is FamilyQuizSessionCompleted) {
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
        final (session, participantId) = switch (state) {
          FamilyQuizSessionWaitingForOthers(:final session, :final participantId) => (session, participantId),
          FamilyQuizSessionAnalyzing(:final session, :final participantId) => (session, participantId),
          _ => (null, null),
        };

        if (session == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isAnalyzing = state is FamilyQuizSessionAnalyzing;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: const Text('Family Quiz'),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Animowana ikona
                  Center(
                    child: isAnalyzing
                        ? const Icon(
                                Icons.auto_awesome_rounded,
                                size: 64,
                                color: AppColors.primary,
                              )
                              .animate(onPlay: (c) => c.repeat())
                              .shimmer(
                                duration: 1200.ms,
                                color: AppColors.primary.withValues(alpha: 0.6),
                              )
                        : const Icon(
                            Icons.hourglass_bottom_rounded,
                            size: 64,
                            color: AppColors.primary,
                          ).animate(onPlay: (c) => c.repeat()).rotate(duration: 2000.ms, curve: Curves.easeInOut),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isAnalyzing ? 'Finding your family\nSoulMutt…' : 'Great job!\nWaiting for others…',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  if (!isAnalyzing)
                    Text(
                      '${state is FamilyQuizSessionWaitingForOthers ? state.completedCount : 0}'
                      ' of '
                      '${session.participants.length} completed',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 32),
                  Text(
                    'Participants',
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
                          isMe: participant.id == participantId,
                        ).animate().fadeIn(
                          duration: 300.ms,
                          delay: (40 * index).ms,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
