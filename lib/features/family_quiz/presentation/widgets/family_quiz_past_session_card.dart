import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_past_results_screen.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_status_chip.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class FamilyQuizPastSessionCard extends StatelessWidget {
  const FamilyQuizPastSessionCard({
    required this.session,
    super.key,
  });

  final FamilyQuizSessionLookup session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.familyQuizSessionCodeValue(session.code),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FamilyQuizStatusChip(status: session.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.familyQuizPastSessionSummary(
              session.participantCount,
              _formatPastSessionDate(session.updatedAt),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FamilyQuizPastResultsScreen(
                      sessionId: session.sessionId,
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
              child: Text(context.l10n.familyQuizViewResults),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatPastSessionDate(DateTime dateTime) {
  final date = dateTime.toLocal();
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year;
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');

  return '$day.$month.$year, $hour:$minute';
}
