import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:flutter/material.dart';

class DogProfileCardAvatar extends StatelessWidget {
  const DogProfileCardAvatar({
    required this.dog,
    this.borderRadius,
    super.key,
  });

  final DogProfile dog;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: dog.photoUrl != null
          ? Image.network(
              dog.photoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => DogImage(
                imageUrl: dog.breedImageEndpointUrl,
                heroTag: '${dog.id}_my_dogs_avatar',
                borderRadius: borderRadius,
              ),
            )
          : DogImage(
              imageUrl: dog.breedImageEndpointUrl,
              heroTag: '${dog.id}_my_dogs_avatar',
              borderRadius: borderRadius,
            ),
    );
  }
}
