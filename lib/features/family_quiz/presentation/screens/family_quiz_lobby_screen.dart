import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/share_service.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_lobby_footer.dart';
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
        final isUpdatingJoining = state.isUpdatingJoining;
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
          bottomNavigationBar: FamilyQuizLobbyFooter(
            isHost: isHost,
            isSoloHost: isSoloHost,
            canStartQuiz: state.canStartQuiz,
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 220),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        FamilyQuizSessionCodeCard(code: session.code),
                        if (isHost) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await sl<ShareService>().shareFamilyQuizInvite(
                                sessionCode: session.code,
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
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: isUpdatingJoining
                                ? null
                                : () => session.joiningClosed
                                      ? context
                                            .read<FamilyQuizSessionCubit>()
                                            .reopenJoining()
                                      : context
                                            .read<FamilyQuizSessionCubit>()
                                            .closeJoining(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: session.joiningClosed
                                  ? AppColors.primary
                                  : Colors.black87,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: isUpdatingJoining
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    session.joiningClosed
                                        ? Icons.lock_open_rounded
                                        : Icons.lock_outline_rounded,
                                  ),
                            label: Text(
                              isUpdatingJoining
                                  ? (session.joiningClosed
                                        ? 'Reopening joining…'
                                        : 'Closing joining…')
                                  : (session.joiningClosed
                                        ? 'Reopen joining'
                                        : 'Close joining'),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isExpiringSoon
                                ? const Color(0xFFFFE0B2)
                                : AppColors.primary.withValues(alpha: 0.08),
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
                                color: isExpiringSoon
                                    ? const Color(0xFF8A5A00)
                                    : AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  expiryMessage,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: isExpiringSoon
                                            ? const Color(0xFF8A5A00)
                                            : AppColors.primary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _FamilyQuizResultTimingCard(
                          isHost: isHost,
                          joiningClosed: session.joiningClosed,
                          participantCount: session.participants.length,
                        ),
                        if (isSoloHost) ...[
                          const SizedBox(height: 12),
                          FamilyQuizSoloHostWarningBanner(
                            sessionCode: session.code,
                          ),
                        ],
                        const SizedBox(height: 24),
                        Text(
                          'Participants (${session.participants.length})',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                        ),
                        const SizedBox(height: 12),
                        ListView.separated(
                          itemCount: session.participants.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final participant = session.participants[index];
                            return FamilyQuizParticipantTile(
                              participant: participant,
                              isMe: participant.id == state.participantId,
                              onRemove:
                                  isHost &&
                                      participant.id != state.participantId
                                  ? () async {
                                      final shouldRemove = await showDialog<bool>(
                                        context: context,
                                        builder: (dialogContext) => AlertDialog(
                                          title: Text(
                                            'Remove ${participant.displayName}?',
                                          ),
                                          content: const Text(
                                            'Their saved answers will be removed from this family session.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(
                                                dialogContext,
                                              ).pop(false),
                                              child: const Text('Cancel'),
                                            ),
                                            FilledButton(
                                              onPressed: () => Navigator.of(
                                                dialogContext,
                                              ).pop(true),
                                              child: const Text('Remove'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (shouldRemove == true &&
                                          context.mounted) {
                                        await context
                                            .read<FamilyQuizSessionCubit>()
                                            .removeParticipant(participant.id);
                                      }
                                    }
                                  : null,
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

class _FamilyQuizResultTimingCard extends StatelessWidget {
  const _FamilyQuizResultTimingCard({
    required this.isHost,
    required this.joiningClosed,
    required this.participantCount,
  });

  final bool isHost;
  final bool joiningClosed;
  final int participantCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final people = participantCount == 1 ? 'person' : 'people';
    final message = isHost
        ? joiningClosed
              ? 'Joining is closed. The $participantCount $people already in this session can still complete their quizzes.'
              : 'Results are calculated automatically when everyone who joins finishes. Closing joining only stops new people from joining.'
        : 'Your answers are saved. The family result will be calculated automatically after everyone in this session finishes.';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.auto_awesome_outlined,
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppColors.textDarkPrimary
                    : AppColors.textLightPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _isExpiringSoon(DateTime expiresAt) {
  return expiresAt.difference(DateTime.now()).inHours < 2;
}

String _buildExpiryMessage(DateTime expiresAt) {
  final remaining = expiresAt.difference(DateTime.now());

  if (remaining.isNegative) {
    return 'Session expired';
  }

  final hours = remaining.inHours;
  final minutes = remaining.inMinutes.remainder(60);

  if (hours > 0) {
    return 'Session expires in ${hours}h ${minutes}m';
  }

  return 'Session expires in ${remaining.inMinutes} min';
}
