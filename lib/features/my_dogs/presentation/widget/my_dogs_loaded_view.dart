// Loaded state — lista psów
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_add_another_dog.dart';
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
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: dogs.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        if (index == dogs.length) {
          return AddAnotherDog(
            isSaving: isSaving,
          );
        }
        return DogProfileCard(
          dog: dogs[index],
        );
      },
    );
  }
}
