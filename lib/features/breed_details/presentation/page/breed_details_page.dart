import 'package:dogality/features/breed_details/presentation/screen/breed_details_screen.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';

class BreedDetailsPage extends StatelessWidget {
  const BreedDetailsPage({
    super.key,
    required this.breed,
    required this.matchPercentage,
  });

  final Breed breed;
  final int matchPercentage;

  @override
  Widget build(BuildContext context) {
    return BreedDetailsScreen(
      breed: breed,
      matchPercentage: matchPercentage,
    );
  }
}
