import 'package:confetti/confetti.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/dog_training/presentation/widget/session_completion_sheet_score_update.dart';
import 'package:dogality/features/dog_training/presentation/widget/session_completion_sheet_stat_pill.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class SessionCompletionSheet extends HookWidget {
  const SessionCompletionSheet({
    required this.result,
    required this.dogName,
    super.key,
  });

  final SessionCompletionResult result;
  final String dogName;

  @override
  Widget build(BuildContext context) {
    final confetti = useMemoized(
      () => ConfettiController(
        duration: const Duration(seconds: 2),
      ),
    );

    useEffect(
      () {
        Future.delayed(
          const Duration(milliseconds: 300),
          confetti.play,
        );
        return confetti.dispose;
      },
      const [],
    );

    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        ConfettiWidget(
          confettiController: confetti,
          blastDirectionality: BlastDirectionality.explosive,
          numberOfParticles: 30,
          gravity: 0.3,
          colors: const [
            Color(0xFF00B4AB),
            Color(0xFFFFD700),
            Color(0xFF4CAF50),
            Color(0xFFFF6B6B),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 28),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text('🎉', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                l10n.trainingSessionComplete,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.trainingGreatWorkWithDog(dogName),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SessionCompletionSheetStatPill(
                    icon: '⚡',
                    label: '+${result.xpGained} XP',
                    highlight: true,
                  ),
                  SessionCompletionSheetStatPill(
                    icon: '🔥',
                    label: l10n.trainingDayStreak(result.newStreak),
                  ),
                  SessionCompletionSheetStatPill(
                    icon: '⭐',
                    label: result.newLevel.label,
                  ),
                ],
              ),
              if (result.leveledUp) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00B4AB).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF00B4AB).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text('🏆', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.trainingLevelUp,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              l10n.trainingReachedLevel(result.newLevel.label),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (result.scoreKey != null && result.newScore != null) ...[
                const SizedBox(height: 20),
                SessionCompletionSheetScoreUpdate(
                  scoreKey: result.scoreKey!,
                  newScore: result.newScore!,
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00B4AB),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    l10n.commonContinue,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
