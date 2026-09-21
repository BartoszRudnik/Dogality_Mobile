import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class FamilyQuizStatusChip extends StatelessWidget {
  const FamilyQuizStatusChip({
    required this.status,
    super.key,
  });

  final FamilyQuizSessionStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      FamilyQuizSessionStatus.waiting => Colors.orange,
      FamilyQuizSessionStatus.inProgress => AppColors.primary,
      FamilyQuizSessionStatus.analyzing => Colors.purple,
      FamilyQuizSessionStatus.completed => Colors.green,
      FamilyQuizSessionStatus.expired => Colors.red,
    };

    final label = switch (status) {
      FamilyQuizSessionStatus.waiting => context.l10n.familyQuizStatusLobby,
      FamilyQuizSessionStatus.inProgress =>
        context.l10n.familyQuizParticipantInProgress,
      FamilyQuizSessionStatus.analyzing =>
        context.l10n.familyQuizStatusAnalyzing,
      FamilyQuizSessionStatus.completed =>
        context.l10n.familyQuizParticipantDone,
      FamilyQuizSessionStatus.expired => context.l10n.familyQuizStatusExpired,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
