import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';

class BreedComparisonHeader extends StatelessWidget {
  const BreedComparisonHeader({
    required this.breed,
    super.key,
  });

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => BreedDetailsPage(
            breed: breed,
            matchPercentage: 0,
          ),
          settings: const RouteSettings(name: 'BreedDetailsPage'),
        ),
      ),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: AspectRatio(
              aspectRatio: 1,
              child: DogImage(
                borderRadius: BorderRadius.circular(16),
                imageUrl: breed.imageUrlEndpoint,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            breed.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
