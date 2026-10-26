import 'package:cached_network_image/cached_network_image.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/after_route_transition.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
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

    final dominantColor = useState<Color?>(null);
    final routeAnimation = ModalRoute.of(context)?.animation;
    useEffect(
      () {
        var disposed = false;

        Future<void> loadPalette() async {
          try {
            final palette = await PaletteGenerator.fromImageProvider(
              ResizeImage(
                CachedNetworkImageProvider(breed.imageUrlEndpoint),
                width: 48,
              ),
              maximumColorCount: 8,
            );
            if (!disposed) {
              dominantColor.value =
                  palette.dominantColor?.color ??
                  palette.vibrantColor?.color ??
                  palette.mutedColor?.color;
            }
          } on Object catch (_) {}
        }

        final cancel = runAfterRouteTransition(
          routeAnimation,
          () => loadPalette().ignore(),
        );

        return () {
          disposed = true;
          cancel();
        };
      },
      [breed.imageUrlEndpoint, routeAnimation],
    );

    var backgroundColor = theme.scaffoldBackgroundColor;
    if (dominantColor.value case final color?) {
      if (isDark) {
        backgroundColor = Color.alphaBlend(
          color.withValues(alpha: 0.15),
          const Color(0xFF121212),
        );
      } else {
        backgroundColor = Color.alphaBlend(
          color.withValues(alpha: 0.1),
          Colors.white,
        );
      }
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, viewport) {
            final wide = viewport.maxWidth >= DogalityLayout.detailsBreakpoint;
            return CustomScrollView(
              slivers: [
                BreedDetailsAppBar(
                  breed: breed,
                  matchPercentage: matchPercentage,
                  dominantColor: dominantColor.value,
                  heroTag: heroTag,
                  expandedHeight: wide ? kToolbarHeight : 350,
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: LayoutBuilder(
                      builder: (context, area) {
                        final summaryWidth = wide
                            ? (area.maxWidth - 24) * 0.38
                            : area.maxWidth;
                        final contentWidth = wide
                            ? area.maxWidth - summaryWidth - 24
                            : area.maxWidth;
                        return Wrap(
                          spacing: 24,
                          runSpacing: 32,
                          children: [
                            SizedBox(
                              width: summaryWidth,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (wide) ...[
                                    AspectRatio(
                                      aspectRatio: 4 / 3,
                                      child: DogImage(
                                        imageUrl: breed.imageUrlEndpoint,
                                        fit: BoxFit.contain,
                                        useHero: false,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                  ],
                                  HeaderSection(
                                    breed: breed,
                                    matchPercentage: matchPercentage,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: contentWidth,
                              child: DogalityContent(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    StatsSection(breed: breed),
                                    const SizedBox(height: 32),
                                    Text(
                                      context.l10n.breedDetailsPersonalityNeeds,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineSmall,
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
                                      context
                                          .l10n
                                          .breedDetailsEssentialStarterPack,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      context.l10n
                                          .breedDetailsStarterPackDescription(
                                            breed.name,
                                          ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color:
                                                Theme.of(context).brightness ==
                                                    Brightness.dark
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
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: BreedDetailsFAB(
        breed: breed,
        analyticsSource: analyticsSource,
      ),
    );
  }
}
