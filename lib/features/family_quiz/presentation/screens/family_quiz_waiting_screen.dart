import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/share_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_participant_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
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
            body: DogalityContent(
              child: Center(child: CircularProgressIndicator()),
            ),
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
        final pendingPeopleLabel = remainingCount == 1
            ? context.l10n.familyQuizPendingParticipant
            : context.l10n.familyQuizPendingParticipants(remainingCount);
        final expiryMessage = _buildExpiryMessage(context, session.expiresAt);
        final isExpiringSoon = _isExpiringSoon(session.expiresAt);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(context.l10n.familyQuizTitle),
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
                                  ? context.l10n.familyQuizReopeningJoining
                                  : context.l10n.familyQuizClosingJoining)
                            : (session.joiningClosed
                                  ? context.l10n.familyQuizReopenJoining
                                  : context.l10n.familyQuizCloseJoining),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  OutlinedButton.icon(
                    onPressed: () async {
                      await sl<ShareService>().shareFamilyQuizInvite(
                        context: context,
                        sessionCode: session.code,
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: Text(context.l10n.familyQuizRemindFamily),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: session.code),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.l10n.familyQuizInviteCodeCopied,
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: Text(context.l10n.familyQuizCopyInviteCode),
                  ),
                  if (isHost &&
                      hasCompletedOwnAnswers &&
                      completedCount > 0) ...[
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () async {
                        final shouldGenerate = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: Text(
                              context.l10n.familyQuizGenerateWithoutTitle(
                                pendingPeopleLabel,
                              ),
                            ),
                            content: Text(
                              context.l10n.familyQuizGenerateWithoutDescription(
                                pendingPeopleLabel,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(false),
                                child: Text(context.l10n.familyQuizKeepWaiting),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                ),
                                child: Text(
                                  context.l10n.familyQuizGenerateWithoutThem,
                                ),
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
                        context.l10n.familyQuizGenerateNowWithout(
                          pendingPeopleLabel,
                        ),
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
                  child: Text(context.l10n.familyQuizLeaveSaved),
                ),
              ],
            ),
          ),
          body: DogalityContent(
            child: SafeArea(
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
                                  color: AppColors.primary.withValues(
                                    alpha: 0.6,
                                  ),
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
                          ? context.l10n.familyQuizFinding
                          : context.l10n.familyQuizWaiting,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isAnalyzing
                          ? context.l10n.familyQuizEveryoneDone
                          : context.l10n.familyQuizProgress(
                              completedCount,
                              session.participants.length,
                              remainingCount,
                            ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (!isAnalyzing) ...[
                      const SizedBox(height: 8),
                      Text(
                        isHost
                            ? (session.joiningClosed
                                  ? context.l10n.familyQuizHostWaitingClosed
                                  : context.l10n.familyQuizHostWaitingOpen)
                            : context.l10n.familyQuizParticipantWaiting,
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
                      context.l10n.familyQuizParticipants,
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
          ),
        );
      },
    );
  }
}

bool _isExpiringSoon(DateTime expiresAt) {
  return expiresAt.difference(DateTime.now()).inMinutes <= 60;
}

String _buildExpiryMessage(BuildContext context, DateTime expiresAt) {
  final remaining = expiresAt.difference(DateTime.now());
  if (remaining.inMinutes <= 0) {
    return context.l10n.familyQuizSessionExpired;
  }

  final hours = remaining.inHours;
  final minutes = remaining.inMinutes.remainder(60);

  if (hours > 0) {
    return context.l10n.familyQuizSessionExpiresHours(hours, minutes);
  }

  return context.l10n.familyQuizSessionExpiresMinutes(remaining.inMinutes);
}
