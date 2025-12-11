import 'package:dogality/features/breed_details/presentation/widgets/stats_row.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({required this.breed, super.key});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vital Stats',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        StatRow(
          label: 'Energy Level',
          value: breed.specs.energyLevel,
          icon: Icons.flash_on_rounded,
        ),
        StatRow(
          label: 'Trainability',
          value: breed.specs.trainability,
          icon: Icons.school_rounded,
        ),
        StatRow(
          label: 'Good with Kids',
          value: breed.specs.kidsFriendly,
          icon: Icons.child_care_rounded,
        ),
        StatRow(
          label: 'Size',
          value: breed.specs.size,
          icon: Icons.height_rounded,
        ),
        StatRow(
          label: 'Protectiveness',
          value: breed.specs.protectiveness,
          icon: Icons.shield_rounded,
        ),
      ],
    );
  }
}
