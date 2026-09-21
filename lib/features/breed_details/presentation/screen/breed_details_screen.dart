import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_details/presentation/widgets/affiliate_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/breed_details_app_bar.dart';
import 'package:dogality/features/breed_details/presentation/widgets/breed_details_fab.dart';
import 'package:dogality/features/breed_details/presentation/widgets/generate_report_card.dart';
import 'package:dogality/features/breed_details/presentation/widgets/header_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/stats_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/tags_wrap.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:palette_generator/palette_generator.dart';

class BreedDetailsScreen extends HookWidget {
  const BreedDetailsScreen({
    required this.breed,
    required this.matchPercentage,
    this.heroTag,
    this.analyticsSource = 'breed_details',
    super.key,
  });

  final Breed breed;
  final int matchPercentage;
  final String? heroTag;
  final String analyticsSource;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    useEffect(
      () {
        sl<AnalyticsService>()
            .logBreedDetailsViewed(
              breedId: breed.id,
              source: analyticsSource,
              matchPercentage: matchPercentage,
            )
            .ignore();
        return null;
      },
      [breed.id, analyticsSource, matchPercentage],
    );

    final paletteFuture = useMemoized(
      () async {
        return PaletteGenerator.fromImageProvider(
          NetworkImage(breed.imageUrlEndpoint),
          maximumColorCount: 20,
        );
      },
      [breed.imageUrlEndpoint],
    );

    final paletteSnapshot = useFuture(paletteFuture);

    Color? dominantColor;
    if (paletteSnapshot.hasData) {
      dominantColor =
          paletteSnapshot.data?.dominantColor?.color ??
          paletteSnapshot.data?.vibrantColor?.color ??
          paletteSnapshot.data?.mutedColor?.color;
    }

    var backgroundColor = theme.scaffoldBackgroundColor;
    if (dominantColor != null) {
      if (isDark) {
        backgroundColor = Color.alphaBlend(
          dominantColor.withValues(alpha: 0.15),
          const Color(0xFF121212),
        );
      } else {
        backgroundColor = Color.alphaBlend(
          dominantColor.withValues(alpha: 0.1),
          Colors.white,
        );
      }
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          BreedDetailsAppBar(
            breed: breed,
            matchPercentage: matchPercentage,
            dominantColor: dominantColor,
            heroTag: heroTag,
          ),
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
                    context.l10n.breedDetailsPersonalityNeeds,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TagsWrap(breed: breed),
                  const SizedBox(height: 16),
                  GenerateReportCard(
                    breed: breed,
                    paywallSource: analyticsSource,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.breedDetailsEssentialStarterPack,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.breedDetailsStarterPackDescription(breed.name),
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
      floatingActionButton: BreedDetailsFAB(
        breed: breed,
        analyticsSource: analyticsSource,
      ),
    );
  }
}
