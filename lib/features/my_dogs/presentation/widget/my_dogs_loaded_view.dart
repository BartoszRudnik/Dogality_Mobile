import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card.dart';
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
    return AdaptiveCardList(
      key: const PageStorageKey('my-dogs'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: dogs.length,
      itemBuilder: (context, index) {
        return DogProfileCard(
          dog: dogs[index],
        );
      },
    );
  }
}
