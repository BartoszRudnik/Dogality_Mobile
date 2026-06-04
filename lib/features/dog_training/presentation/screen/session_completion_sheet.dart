import 'package:confetti/confetti.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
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
      () => ConfettiController(duration: const Duration(seconds: 2)),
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
                'Session Complete!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Great work with $dogName',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatPill(
                    icon: '⚡',
                    label: '+${result.xpGained} XP',
                    highlight: true,
                  ),
                  _StatPill(
                    icon: '🔥',
                    label: '${result.newStreak}-day streak',
                  ),
                  _StatPill(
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
                            const Text(
                              'Level Up!',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              'You reached ${result.newLevel.label}',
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
                _ScoreUpdate(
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
                  child: const Text(
                    "See Tomorrow's Plan",
                    style: TextStyle(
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

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final String icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF00B4AB).withValues(alpha: 0.1) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: highlight ? const Color(0xFF00B4AB) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreUpdate extends StatelessWidget {
  const _ScoreUpdate({
    required this.scoreKey,
    required this.newScore,
  });

  final String scoreKey;
  final int newScore;

  static const _labels = {
    'leash': ('🦮', 'Leash Score'),
    'recall': ('📣', 'Recall Score'),
    'focus': ('👁', 'Focus Score'),
    'calm': ('😌', 'Calm Score'),
    'impulse': ('🧠', 'Impulse Control'),
  };

  @override
  Widget build(BuildContext context) {
    final meta = _labels[scoreKey] ?? ('📊', 'Behavior Score');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(meta.$1, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              '${meta.$2}  $newScore / 100',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: newScore / 100,
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation(Color(0xFF00B4AB)),
          ),
        ),
      ],
    );
  }
}
