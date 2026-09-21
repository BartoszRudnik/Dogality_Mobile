import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class FamilyQuizParticipantTile extends StatelessWidget {
  const FamilyQuizParticipantTile({
    required this.participant,
    required this.isMe,
    this.onRemove,
    super.key,
  });

  final FamilyQuizParticipant participant;
  final bool isMe;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (icon, iconColor, label) = switch (participant.status) {
      FamilyQuizParticipantStatus.joined => (
        Icons.hourglass_top_rounded,
        isDark ? Colors.grey[400]! : Colors.grey[500]!,
        context.l10n.familyQuizParticipantWaitingStatus,
      ),
      FamilyQuizParticipantStatus.started => (
        Icons.edit_rounded,
        AppColors.primary,
        context.l10n.familyQuizParticipantInProgress,
      ),
      FamilyQuizParticipantStatus.completed => (
        Icons.check_circle_rounded,
        Colors.green,
        context.l10n.familyQuizParticipantDone,
      ),
    };

    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: Text(
            participant.displayName.isNotEmpty
                ? participant.displayName[0].toUpperCase()
                : '?',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            isMe
                ? context.l10n.familyQuizParticipantYou(participant.displayName)
                : participant.displayName,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: iconColor),
        ),
        if (onRemove != null) ...[
          const SizedBox(width: 4),
          IconButton(
            tooltip: context.l10n.familyQuizRemoveParticipant,
            onPressed: onRemove,
            icon: const Icon(Icons.person_remove_outlined),
            color: Colors.redAccent,
          ),
        ],
      ],
    );
  }
}
