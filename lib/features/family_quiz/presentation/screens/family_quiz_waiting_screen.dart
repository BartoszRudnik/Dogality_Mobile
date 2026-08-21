import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/share_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_participant_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizWaitingScreen extends StatelessWidget {
  const FamilyQuizWaitingScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FamilyQuizSessionCubit, FamilyQuizSessionState>(
      builder: (context, state) {
        final (session, participantId, role) = switch (state) {
          FamilyQuizSessionWaitingForOthers(
            :final session,
            :final participantId,
            :final role,
          ) =>
            (session, participantId, role),
          FamilyQuizSessionAnalyzing(
            :final session,
            :final participantId,
            :final role,
          ) =>
            (session, participantId, role),
          _ => (null, null, null),
        };

        if (session == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isAnalyzing = state is FamilyQuizSessionAnalyzing;
        final isHost = role == FamilyQuizSessionRole.host;
        final isUpdatingJoining =
            state is FamilyQuizSessionWaitingForOthers &&
            state.isUpdatingJoining;
        final hasCompletedOwnAnswers = session.participants.any(
          (participant) =>
              participant.id == participantId &&
              participant.status == FamilyQuizParticipantStatus.completed,
        );
        final completedCount = state is FamilyQuizSessionWaitingForOthers
            ? state.completedCount
            : session.participants
                  .where((participant) => participant.completedAt != null)
                  .length;
        final remainingCount = (session.participants.length - completedCount)
            .clamp(0, session.participants.length);
        final expiryMessage = _buildExpiryMessage(session.expiresAt);
        final isExpiringSoon = _isExpiringSoon(session.expiresAt);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: const Text('Family Quiz'),
            centerTitle: true,
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isAnalyzing && remainingCount > 0) ...[
                  if (isHost) ...[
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
                      icon: isUpdatingJoining
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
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
                    const SizedBox(height: 8),
                  ],
                  OutlinedButton.icon(
                    onPressed: () async {
                      await sl<ShareService>().shareFamilyQuizInvite(
                        sessionCode: session.code,
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Remind family'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: session.code),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invite code copied.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy invite code'),
                  ),
                  if (isHost &&
                      hasCompletedOwnAnswers &&
                      completedCount > 0) ...[
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () async {
                        final pendingPeopleLabel = remainingCount == 1
                            ? '1 participant'
                            : '$remainingCount participants';
                        final shouldGenerate = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: Text(
                              'Generate without $pendingPeopleLabel?',
                            ),
                            content: Text(
                              '$pendingPeopleLabel ${remainingCount == 1 ? 'has' : 'have'} not finished. They will not be included in this result, and joining will close. You can start a new session to include them later.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(false),
                                child: const Text('Keep waiting'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                ),
                                child: const Text('Generate without them'),
                              ),
                            ],
                          ),
                        );
                        if (shouldGenerate == true && context.mounted) {
                          await context
                              .read<FamilyQuizSessionCubit>()
                              .generateWithCompletedAnswers();
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: Text(
                        'Generate now without ${remainingCount == 1 ? '1 participant' : '$remainingCount participants'}',
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () async {
                    await context.read<FamilyQuizSessionCubit>().leaveSession();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: const Text('Leave — we’ll save your session'),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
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
                              )
                              .animate(onPlay: (c) => c.repeat())
                              .rotate(
                                duration: 2000.ms,
                                curve: Curves.easeInOut,
                              ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isAnalyzing
                        ? 'Finding your family\nSoulMutt…'
                        : 'Great job!\nWaiting for others…',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isAnalyzing
                        ? 'Everyone is done. We are combining your answers into one family result now.'
                        : '$completedCount of ${session.participants.length} people finished · $remainingCount left',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!isAnalyzing) ...[
                    const SizedBox(height: 8),
                    Text(
                      isHost
                          ? 'The result will be calculated automatically when the remaining people finish. ${session.joiningClosed ? 'Joining is closed, but current participants can still answer.' : 'Closing joining only stops new people from joining.'}'
                          : 'Your answers are saved. The family result will appear automatically after everyone in this session finishes.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        height: 1.35,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isExpiringSoon
                          ? const Color(0xFFFFF3E0)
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
                          onRemove:
                              isHost &&
                                  participant.id != participantId &&
                                  !isAnalyzing
                              ? () => context
                                    .read<FamilyQuizSessionCubit>()
                                    .removeParticipant(participant.id)
                              : null,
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
