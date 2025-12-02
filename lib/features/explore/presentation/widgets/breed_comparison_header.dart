import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BreedComparisonHeader extends StatelessWidget {
  const BreedComparisonHeader({required this.breed, super.key});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DogImage(
          borderRadius: BorderRadius.circular(16),
          imageUrl: breed.imageUrlEndpoint,
          height: 120,
          width: 120,
        ),
        const SizedBox(height: 12),
        Text(
          breed.name,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
