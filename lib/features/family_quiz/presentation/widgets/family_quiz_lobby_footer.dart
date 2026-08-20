import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizLobbyFooter extends StatelessWidget {
  const FamilyQuizLobbyFooter({
    required this.isHost,
    required this.isSoloHost,
    required this.canStartQuiz,
    super.key,
  });

  final bool isHost;
  final bool isSoloHost;
  final bool canStartQuiz;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: canStartQuiz
                ? () async {
                    if (isHost && isSoloHost) {
                      final shouldStart = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Start alone?'),
                          content: const Text(
                            'You are the only participant right now. You can still invite others later unless you close joining.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(false),
                              child: const Text('Invite family first'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(true),
                              child: const Text('Start anyway'),
                            ),
                          ],
                        ),
                      );

                      if (shouldStart != true || !context.mounted) {
                        return;
                      }
                    }

                    await context.read<FamilyQuizSessionCubit>().startMyQuiz();
                  }
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              isHost ? 'Set shared home details' : 'Answer my preferences',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isHost
                ? 'You will set the shared home details first. Everyone then answers only their own preferences.'
                : 'You can answer your preferences now. The host adds shared home details separately, and your answers stay personal.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
