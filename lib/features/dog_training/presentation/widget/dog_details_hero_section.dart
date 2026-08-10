import 'package:dogality/features/dog_training/presentation/widget/behavior_score_row.dart';
import 'package:dogality/features/dog_training/presentation/widget/stat_card.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';

class DogDetailsHeroSection extends StatelessWidget {
  const DogDetailsHeroSection({
    required this.dog,
    required this.breed,
    super.key,
  });

  final DogProfile dog;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final scores = <ScoreItem>[
      ScoreItem(
        emoji: '🦮',
        label: 'Leash',
        value: dog.behaviorScores.leash,
      ),
      ScoreItem(
        emoji: '📣',
        label: 'Recall',
        value: dog.behaviorScores.recall,
      ),
      ScoreItem(
        emoji: '👁',
        label: 'Focus',
        value: dog.behaviorScores.focus,
      ),
      ScoreItem(
        emoji: '😌',
        label: 'Calm',
        value: dog.behaviorScores.calm,
      ),
      ScoreItem(
        emoji: '🧠',
        label: 'Impulse',
        value: dog.behaviorScores.impulse,
      ),
    ];

    final visibleScores = scores.where((score) => score.value > 0).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (dog.isConsidering) ...[
            Text(
              'Planning profile',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Explore the routine this breed may need before you bring them home.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
          ],
          if (dog.ageInYears != null)
            Text(
              '${breed.name} · ${dog.ageInYears} ${_yearLabel(dog.ageInYears!)}',
              style: theme.textTheme.bodyLarge,
            )
          else if (dog.approximateAge != null)
            Text(
              '${breed.name} · ${_approximateAgeLabel(dog.approximateAge!)}',
              style: theme.textTheme.bodyLarge,
            )
          else
            Text(
              breed.name,
              style: theme.textTheme.bodyLarge,
            ),
          if (!dog.isConsidering) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    emoji: '🔥',
                    value: '${dog.currentStreak}',
                    label: 'Streak',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    emoji: '⭐',
                    value: '${dog.sessionsCompleted}',
                    label: 'Sessions',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    emoji: '🏆',
                    value: 'Lv. ${dog.level.value}',
                    label: dog.level.label,
                  ),
                ),
              ],
            ),
          ],
          if (!dog.isConsidering && visibleScores.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Progress',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...visibleScores.map(
              (score) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BehaviorScoreRow(score: score),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _yearLabel(int age) => age == 1 ? 'year' : 'years';

  String _approximateAgeLabel(String age) => switch (age) {
    'puppy' => 'Puppy',
    'young' => 'Young adult',
    'adult' => 'Adult',
    'senior' => 'Senior',
    _ => 'Age unknown',
  };
}
