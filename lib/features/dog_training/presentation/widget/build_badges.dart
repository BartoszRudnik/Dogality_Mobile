import 'package:dogality/features/dog_training/presentation/widget/badge_chip.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';

List<BadgeItem> buildBadges(DogProfile dog) {
  final badges = <BadgeItem>[];

  if (dog.sessionsCompleted >= 1) {
    badges.add(
      const BadgeItem(
        emoji: '🐾',
        title: 'First Step',
        subtitle: 'Completed first session',
      ),
    );
  }

  if (dog.currentStreak >= 3) {
    badges.add(
      const BadgeItem(
        emoji: '🔥',
        title: 'On Fire',
        subtitle: '3-day streak',
      ),
    );
  }

  if (dog.sessionsCompleted >= 10) {
    badges.add(
      const BadgeItem(
        emoji: '⭐',
        title: 'Getting Good',
        subtitle: '10 sessions done',
      ),
    );
  }

  if (dog.longestStreak >= 7) {
    badges.add(
      const BadgeItem(
        emoji: '🏆',
        title: 'Perfect Week',
        subtitle: '7-day streak',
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
      const BadgeItem(
        emoji: '🎯',
        title: 'Focused Pup',
        subtitle: 'Score reached 50+',
      ),
    );
  }

  return badges;
}
