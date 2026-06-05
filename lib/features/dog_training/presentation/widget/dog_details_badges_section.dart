import 'package:dogality/features/dog_training/presentation/widget/badge_chip.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:flutter/material.dart';

class DogDetailsBadgesSection extends StatelessWidget {
  const DogDetailsBadgesSection({
    required this.dog,
    super.key,
  });

  final DogProfile dog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badges = _buildBadges(dog);

    return (badges.isNotEmpty)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                'Badges',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 104,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: badges.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => BadgeChip(
                    badge: badges[index],
                  ),
                ),
              ),
            ],
          )
        : const SizedBox.shrink();
  }

  List<BadgeItem> _buildBadges(DogProfile dog) {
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
}
