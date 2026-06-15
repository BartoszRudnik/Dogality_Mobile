import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/share_service.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_participant_tile.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_session_code_card.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_solo_host_warning_banner.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizLobbyScreen extends StatelessWidget {
  const FamilyQuizLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FamilyQuizSessionCubit, FamilyQuizSessionState>(
      builder: (context, state) {
        if (state is! FamilyQuizSessionLobby) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = state.session;
        final isHost = state.role == FamilyQuizSessionRole.host;
        final isSoloHost = isHost && session.participants.length == 1;
        final expiryMessage = _buildExpiryMessage(session.expiresAt);
        final isExpiringSoon = _isExpiringSoon(session.expiresAt);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Waiting Room'),
            centerTitle: true,
          ),
          bottomNavigationBar: _FamilyQuizLobbyFooter(
            isHost: isHost,
            isSoloHost: isSoloHost,
            canStartQuiz: state.canStartQuiz,
            sessionCode: session.code,
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 220),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        FamilyQuizSessionCodeCard(code: session.code),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isExpiringSoon ? const Color(0xFFFFCC80) : AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isExpiringSoon
                                  ? const Color(0xFFFFCC80)
                                  : AppColors.primary.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 18,
                                color: isExpiringSoon ? const Color(0xFFFFCC80) : AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  expiryMessage,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: isExpiringSoon ? const Color(0xFFFFCC80) : AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (isSoloHost) ...[
                          FamilyQuizSoloHostWarningBanner(sessionCode: session.code),
                          const SizedBox(height: 16),
                        ],
                        Text(
                          'Participants (${session.participants.length})',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.separated(
                          itemCount: session.participants.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final participant = session.participants[index];
                            return FamilyQuizParticipantTile(
                              participant: participant,
                              isMe: participant.id == state.participantId,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _FamilyQuizLobbyFooter extends StatelessWidget {
  const _FamilyQuizLobbyFooter({
    required this.isHost,
    required this.isSoloHost,
    required this.canStartQuiz,
    required this.sessionCode,
  });

  final bool isHost;
  final bool isSoloHost;
  final bool canStartQuiz;
  final String sessionCode;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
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
            if (isHost) ...[
              OutlinedButton.icon(
                onPressed: () async {
                  await sl<ShareService>().shareFamilyQuizInvite(
                    sessionCode: sessionCode,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.share_rounded),
                label: const Text(
                  'Invite family',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: canStartQuiz
                  ? () async {
                      if (isHost && isSoloHost) {
                        final shouldStart = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Start alone?'),
                            content: const Text(
                              'You are the only participant in this session right now. If you start now, nobody else will be able to join this session later.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(dialogContext).pop(false),
                                child: const Text('Invite family first'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.of(dialogContext).pop(true),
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
              child: const Text(
                "I'm ready - start my quiz",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isHost
                  ? 'Others can join using the code above and start on their own devices before the session expires.'
                  : 'Your answers stay separate. We combine everyone’s preferences into one family result before the session expires.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

bool _isExpiringSoon(DateTime expiresAt) {
  return expiresAt.difference(DateTime.now()).inMinutes <= 60;
}

String _buildExpiryMessage(DateTime expiresAt) {
  final remaining = expiresAt.difference(DateTime.now());
  if (remaining.inMinutes <= 0) {
    return 'Session is about to expire.';
  }

  final hours = remaining.inHours;
  final minutes = remaining.inMinutes.remainder(60);

  if (hours > 0) {
    return 'Session expires in ${hours}h ${minutes}m';
  }

  return 'Session expires in ${remaining.inMinutes} min';
}
