import 'package:dogality/features/dog_training/presentation/widget/badge_chip.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

List<BadgeItem> buildBadges(BuildContext context, DogProfile dog) {
  final badges = <BadgeItem>[];

  if (dog.sessionsCompleted >= 1) {
    badges.add(
      BadgeItem(
        emoji: '🐾',
        title: context.l10n.trainingBadgeFirstStep,
        subtitle: context.l10n.trainingBadgeFirstStepDescription,
      ),
    );
  }

  if (dog.currentStreak >= 3) {
    badges.add(
      BadgeItem(
        emoji: '🔥',
        title: context.l10n.trainingBadgeOnFire,
        subtitle: context.l10n.trainingBadgeOnFireDescription,
      ),
    );
  }

  if (dog.sessionsCompleted >= 10) {
    badges.add(
      BadgeItem(
        emoji: '⭐',
        title: context.l10n.trainingBadgeGettingGood,
        subtitle: context.l10n.trainingBadgeGettingGoodDescription,
      ),
    );
  }

  if (dog.longestStreak >= 7) {
    badges.add(
      BadgeItem(
        emoji: '🏆',
        title: context.l10n.trainingBadgePerfectWeek,
        subtitle: context.l10n.trainingBadgePerfectWeekDescription,
      ),
    );
  }

  final hasStrongScore = [
    dog.behaviorScores.leash,
    dog.behaviorScores.recall,
    dog.behaviorScores.focus,
    dog.behaviorScores.calm,
    dog.behaviorScores.impulse,
  ].any((score) => score >= 50);

  if (hasStrongScore) {
    badges.add(
      BadgeItem(
        emoji: '🎯',
        title: context.l10n.trainingBadgeFocusedPup,
        subtitle: context.l10n.trainingBadgeFocusedPupDescription,
      ),
    );
  }

  return badges;
}
