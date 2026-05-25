import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';

class DogDetailsHeroSection extends StatelessWidget {
  const DogDetailsHeroSection({
    required this.dog,
    required this.breed,
    required this.completedCount,
    super.key,
  });

  final DogProfile dog;
  final Breed breed;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (dog.ageInYears != null) ...[
            Text(
              'Age: ${dog.ageInYears} ${_yearLabel(dog.ageInYears!)}',
            ),
            const SizedBox(height: 8),
          ],
          Text(
            'Breed: ${breed.name}',
          ),
          const SizedBox(height: 8),
          Text(
            'Sessions completed: $completedCount',
          ),
        ],
      ),
    );
  }

  String _yearLabel(int age) => age == 1 ? 'year' : 'years';
}
