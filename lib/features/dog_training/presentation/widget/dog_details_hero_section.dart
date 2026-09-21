import 'package:dogality/features/dog_training/presentation/widget/behavior_score_row.dart';
import 'package:dogality/features/dog_training/presentation/widget/stat_card.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/l10n/l10n.dart';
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
        label: context.l10n.trainingScoreLeash,
        value: dog.behaviorScores.leash,
      ),
      ScoreItem(
        emoji: '📣',
        label: context.l10n.trainingScoreRecall,
        value: dog.behaviorScores.recall,
      ),
      ScoreItem(
        emoji: '👁',
        label: context.l10n.trainingScoreFocus,
        value: dog.behaviorScores.focus,
      ),
      ScoreItem(
        emoji: '😌',
        label: context.l10n.trainingScoreCalm,
        value: dog.behaviorScores.calm,
      ),
      ScoreItem(
        emoji: '🧠',
        label: context.l10n.trainingScoreImpulse,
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
              context.l10n.trainingPlanningProfile,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.trainingPlanningProfileDescription,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
          ],
          if (dog.ageInYears != null)
            Text(
              context.l10n.trainingBreedAge(breed.name, dog.ageInYears!),
              style: theme.textTheme.bodyLarge,
            )
          else if (dog.approximateAge != null)
            Text(
              '${breed.name} · ${_approximateAgeLabel(context, dog.approximateAge!)}',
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
                    label: context.l10n.trainingStreak,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    emoji: '⭐',
                    value: '${dog.sessionsCompleted}',
                    label: context.l10n.trainingSessions,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    emoji: '🏆',
                    value: context.l10n.trainingLevel(dog.level.value),
                    label: _levelLabel(context, dog.level.name),
                  ),
                ),
              ],
            ),
          ],
          if (!dog.isConsidering && visibleScores.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              context.l10n.trainingProgress,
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

  String _approximateAgeLabel(BuildContext context, String age) =>
      switch (age) {
        'puppy' => context.l10n.addDogAgePuppy,
        'young' => context.l10n.addDogAgeYoung,
        'adult' => context.l10n.addDogAgeAdult,
        'senior' => context.l10n.addDogAgeSenior,
        _ => context.l10n.trainingAgeUnknown,
      };

  String _levelLabel(BuildContext context, String level) => switch (level) {
    'pup' => context.l10n.trainingLevelPup,
    'learner' => context.l10n.trainingLevelLearner,
    'goodDog' => context.l10n.trainingLevelGoodDog,
    'pro' => context.l10n.trainingLevelPro,
    'expert' => context.l10n.trainingLevelExpert,
    'champion' => context.l10n.trainingLevelChampion,
    _ => context.l10n.trainingLevelLearner,
  };
}
