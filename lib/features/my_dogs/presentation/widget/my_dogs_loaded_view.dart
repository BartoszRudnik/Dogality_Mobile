// Loaded state — lista psów
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/utils/open_add_dog_sheet.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_header.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class MyDogsLoadedView extends StatelessWidget {
  const MyDogsLoadedView({
    required this.dogs,
    required this.isSaving,
    super.key,
  });

  final List<DogProfile> dogs;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const MyDogsHeader(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: dogs.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == dogs.length) {
                return _AddAnotherCard(isSaving: isSaving);
              }
              return DogProfileCard(dog: dogs[index]);
            },
          ),
        ),
      ],
    );
  }
}

class _AddAnotherCard extends StatelessWidget {
  const _AddAnotherCard({
    required this.isSaving,
  });

  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSaving ? null : () => openAddDogSheet(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.4),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: AppColors.primary),
            SizedBox(width: 8),
            Text(
              'Add another dog',
            ),
          ],
        ),
      ),
    );
  }
}
