import 'package:dogality/features/dog_training/presentation/widget/badge_chip.dart';
import 'package:dogality/features/dog_training/presentation/widget/build_badges.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/l10n/l10n.dart';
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
    final badges = buildBadges(context, dog);

    return (badges.isNotEmpty)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text(
                context.l10n.trainingBadges,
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
}
