import 'package:dogality/features/breed_details/presentation/widgets/affiliate_card.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';

class AffiliateSection extends StatelessWidget {
  const AffiliateSection({required this.breed, super.key});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final isLarge = breed.specs.size >= 4;
    final isHighEnergy = breed.specs.energyLevel >= 4;

    return Column(
      children: [
        AffiliateCard(
          title: isLarge
              ? 'Best Food for Large Breeds'
              : 'Nutrition for Small Dogs',
          subtitle:
              "Vet recommended formula for ${isLarge ? 'joint support' : 'active metabolism'}.",
          imageUrl: 'https://img.icons8.com/color/96/dog-bowl.png',
          buttonText: 'Check Price on Amazon',
          breedId: breed.id,
          productType: 'food',

          affiliateUrl:
              "https://www.amazon.com/s?k=best+dog+food+for+${breed.name.replaceAll(' ', '+')}",
        ),
        const SizedBox(height: 12),
        AffiliateCard(
          title: isHighEnergy
              ? 'Durable Toys for Active Dogs'
              : 'Cozy Beds for Napping',
          subtitle: isHighEnergy
              ? 'Burn that extra energy!'
              : 'Perfect for your couch potato.',
          imageUrl: 'https://img.icons8.com/color/96/dog-bone.png',
          buttonText: 'View Best Sellers',
          breedId: breed.id,
          productType: 'toys',
          affiliateUrl:
              "https://www.amazon.com/s?k=dog+toys+for+${breed.name.replaceAll(' ', '+')}",
        ),
      ],
    );
  }
}
