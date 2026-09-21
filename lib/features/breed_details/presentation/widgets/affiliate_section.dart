import 'package:dogality/features/breed_details/presentation/widgets/affiliate_card.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/l10n/l10n.dart';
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
              ? context.l10n.affiliateLargeFoodTitle
              : context.l10n.affiliateSmallFoodTitle,
          subtitle: isLarge
              ? context.l10n.affiliateLargeFoodDescription
              : context.l10n.affiliateSmallFoodDescription,
          imageUrl: 'https://img.icons8.com/color/96/dog-bowl.png',
          buttonText: context.l10n.affiliateCheckPrice,
          breedId: breed.id,
          productType: 'food',

          affiliateUrl:
              "https://www.amazon.com/s?k=best+dog+food+for+${breed.name.replaceAll(' ', '+')}",
        ),
        const SizedBox(height: 12),
        AffiliateCard(
          title: isHighEnergy
              ? context.l10n.affiliateActiveToysTitle
              : context.l10n.affiliateCozyBedsTitle,
          subtitle: isHighEnergy
              ? context.l10n.affiliateActiveToysDescription
              : context.l10n.affiliateCozyBedsDescription,
          imageUrl: 'https://img.icons8.com/color/96/dog-bone.png',
          buttonText: context.l10n.affiliateViewBestSellers,
          breedId: breed.id,
          productType: 'toys',
          affiliateUrl:
              "https://www.amazon.com/s?k=dog+toys+for+${breed.name.replaceAll(' ', '+')}",
        ),
      ],
    );
  }
}
