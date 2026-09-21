import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_active_family_quiz_sessions.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_active_session_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class FamilyQuizActiveSessionsSection extends StatelessWidget {
  const FamilyQuizActiveSessionsSection({
    required this.userId,
    super.key,
  });

  final String userId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return StreamBuilder<List<FamilyQuizSessionLookup>>(
      stream: sl<WatchActiveFamilyQuizSessions>().call(userId: userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: Colors.red[400],
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.familyQuizActiveSessionsLoadFailed,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final sessions = snapshot.data ?? const <FamilyQuizSessionLookup>[];
        if (sessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.familyQuizActiveSessions,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.familyQuizActiveSessionsEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.familyQuizActiveSessions,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...sessions.map(
              (session) => FamilyQuizActiveSessionCard(session: session),
            ),
          ],
        );
      },
    );
  }
}
