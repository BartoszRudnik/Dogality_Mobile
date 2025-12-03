import 'package:dogality/features/breed_details/presentation/widgets/affiliate_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/breed_details_app_bar.dart';
import 'package:dogality/features/breed_details/presentation/widgets/breed_details_fab.dart';
import 'package:dogality/features/breed_details/presentation/widgets/header_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/premium_locked_content.dart';
import 'package:dogality/features/breed_details/presentation/widgets/stats_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/tags_wrap.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BreedDetailsScreen extends StatelessWidget {
  const BreedDetailsScreen({
    required this.breed,
    required this.matchPercentage,
    super.key,
  });

  final Breed breed;
  final int matchPercentage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          BreedDetailsAppBar(breed: breed),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderSection(
                    breed: breed,
                    matchPercentage: matchPercentage,
                  ),
                  const SizedBox(height: 32),
                  StatsSection(breed: breed),
                  const SizedBox(height: 32),
                  Text(
                    'Personality & Needs',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TagsWrap(breed: breed),
                  const SizedBox(height: 32),
                  PremiumLockedContent(
                    breedName: breed.name,
                    onUnlockTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Premium flow coming soon!'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Essential Starter Pack',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Recommended items for ${breed.name}'s specific needs.",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textDarkSecondary
                          : AppColors.textLightSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AffiliateSection(breed: breed),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: const BreedDetailsFAB(),
    );
  }
}
