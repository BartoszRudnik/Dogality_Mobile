import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/utils/explore_filter_localization.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi_message.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExploreScreenList extends StatelessWidget {
  const ExploreScreenList({required this.state, super.key});

  final ExploreState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBaseColor = isDark
        ? AppColors.surfaceDark
        : AppColors.surfaceLight;
    final borderColor = isDark ? Colors.grey[800]! : Colors.grey[200]!;
    const selectedBorderColor = AppColors.primary;

    final selectedBgColor = isDark
        ? AppColors.primary.withValues(
            alpha: 0.15,
          )
        : const Color(0xFFE0F2F1);

    if (state is ExploreLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state is ExploreError) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _ExploreLoadError(
          onRetry: context.read<ExploreCubit>().retry,
        ),
      );
    }

    if (state is ExploreLoaded) {
      final loadedState = state as ExploreLoaded;
      final cubit = context.read<ExploreCubit>();

      Future<void> openBreed(
        Breed breed, {
        int matchPercentage = 0,
        String source = 'explore_catalog',
      }) async {
        final route = MaterialPageRoute<void>(
          builder: (_) => BreedDetailsPage(
            breed: breed,
            matchPercentage: matchPercentage,
            analyticsSource: source,
          ),
          settings: const RouteSettings(name: 'BreedDetailsPage'),
        );
        await Navigator.of(context).push(route);
        await route.completed;
        if (cubit.isClosed) return;
        cubit.recordRecentlyViewedBreed(breed.id).ignore();
        cubit.refreshPersonalLibrary().ignore();
      }

      if (loadedState.filteredBreeds.isEmpty) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: _ExploreEmptyState(
            searchQuery: loadedState.searchQuery,
            filterLabels: loadedState.filter.localizedLabels(context),
            onClear: context.read<ExploreCubit>().clearSearchAndFilters,
          ),
        );
      }

      final shouldShowPersonalSections =
          !loadedState.isSelectionMode &&
          loadedState.searchQuery.isEmpty &&
          !loadedState.filter.isActive;
      final savedBreeds = loadedState.allBreeds
          .where((breed) => loadedState.savedBreedIds.contains(breed.id))
          .toList();
      final recentlyViewedBreeds = _breedsForIds(
        loadedState.recentlyViewedBreedIds,
        loadedState.allBreeds,
      );

      return SliverMainAxisGroup(
        slivers: [
          if (loadedState.isSelectionMode && loadedState.selectedIds.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: DogiMessage(
                  mood: DogiMood.curious,
                  screen: 'explore',
                  contextName: 'comparison_empty',
                  message: context.l10n.dogiCompare,
                ),
              ),
            ),
          if (shouldShowPersonalSections &&
              (loadedState.latestQuizMatches.isNotEmpty ||
                  savedBreeds.isNotEmpty ||
                  recentlyViewedBreeds.isNotEmpty))
            SliverToBoxAdapter(
              child: _ExplorePersonalSections(
                latestQuizMatches: loadedState.latestQuizMatches,
                savedBreeds: savedBreeds,
                recentlyViewedBreeds: recentlyViewedBreeds,
                onBreedTapped: openBreed,
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final breed = loadedState.filteredBreeds[index];
                  final isSelected = loadedState.selectedIds.contains(breed.id);
                  final isSelectionMode = loadedState.isSelectionMode;
                  final isSaved = loadedState.savedBreedIds.contains(breed.id);
                  final hasUnlockedReport = loadedState.unlockedReportBreedIds
                      .contains(breed.id);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: GestureDetector(
                      onTap: () async {
                        if (isSelectionMode) {
                          context.read<ExploreCubit>().toggleBreedSelection(
                            breed.id,
                          );
                        } else {
                          await openBreed(breed);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? selectedBgColor : cardBaseColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? selectedBorderColor
                                : borderColor,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (isSelectionMode)
                              Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: Icon(
                                  isSelected
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.grey[400],
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(4),
                              child: DogImage(
                                borderRadius: BorderRadius.circular(8),
                                imageUrl: breed.imageUrlEndpoint,
                                width: 88,
                                height: 88,
                                cacheWidth: 88,
                                useHero: false,
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  10,
                                  8,
                                  10,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            breed.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 16,
                                                ),
                                          ),
                                        ),
                                        if (isSaved)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 6,
                                            ),
                                            child: Tooltip(
                                              message: context
                                                  .l10n
                                                  .exploreSavedBreed,
                                              child: const Icon(
                                                Icons.favorite,
                                                size: 16,
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: _cardTraits(context, breed)
                                          .map(
                                            (trait) => _BreedTraitChip(
                                              label: trait,
                                            ),
                                          )
                                          .toList(),
                                    ),
                                    if (hasUnlockedReport) ...[
                                      const SizedBox(height: 7),
                                      const _ReportUnlockedBadge(),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (!isSelectionMode)
                              Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Icon(
                                  Icons.chevron_right,
                                  color: isDark
                                      ? Colors.grey[600]
                                      : Colors.grey[300],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: loadedState.filteredBreeds.length,
              ),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  List<String> _cardTraits(BuildContext context, Breed breed) {
    final size = switch (breed.specs.size) {
      <= 2 => context.l10n.exploreSizeSmall,
      3 => context.l10n.exploreSizeMedium,
      _ => context.l10n.exploreSizeLarge,
    };
    final energy = switch (breed.specs.energyLevel) {
      <= 2 => context.l10n.exploreTraitLowEnergy,
      3 => context.l10n.exploreTraitModerateEnergy,
      _ => context.l10n.exploreTraitHighEnergy,
    };
    final lifestyleTrait = breed.specs.kidsFriendly >= 4
        ? context.l10n.exploreTraitFamilyFriendly
        : breed.specs.trainability >= 4
        ? context.l10n.exploreQuickEasyTraining
        : breed.specs.groomingNeeds <= 2
        ? context.l10n.exploreQuickLowGrooming
        : breed.specs.barkingLevel <= 2
        ? context.l10n.exploreQuickQuiet
        : context.l10n.exploreTraitIndependent;

    return [size, energy, lifestyleTrait];
  }

  List<Breed> _breedsForIds(Iterable<String> ids, List<Breed> allBreeds) {
    final breedsById = {for (final breed in allBreeds) breed.id: breed};
    return ids.map((id) => breedsById[id]).whereType<Breed>().toList();
  }
}

class _BreedTraitChip extends StatelessWidget {
  const _BreedTraitChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.primary.withValues(alpha: 0.18)
            : const Color(0xFFE0F2F1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: isDark ? Colors.white : AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReportUnlockedBadge extends StatelessWidget {
  const _ReportUnlockedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.lock_open_rounded,
            size: 13,
            color: AppColors.success,
          ),
          const SizedBox(width: 4),
          Text(
            context.l10n.exploreReportUnlocked,
            style: const TextStyle(
              color: AppColors.success,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplorePersonalSections extends StatelessWidget {
  const _ExplorePersonalSections({
    required this.latestQuizMatches,
    required this.savedBreeds,
    required this.recentlyViewedBreeds,
    required this.onBreedTapped,
  });

  final List<QuizMatch> latestQuizMatches;
  final List<Breed> savedBreeds;
  final List<Breed> recentlyViewedBreeds;
  final Future<void> Function(
    Breed breed, {
    int matchPercentage,
    String source,
  })
  onBreedTapped;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          if (latestQuizMatches.isNotEmpty)
            _PersonalBreedSection(
              title: context.l10n.exploreQuizMatches,
              subtitle: context.l10n.exploreFromLatestQuiz,
              source: 'explore_quiz_matches',
              items: latestQuizMatches
                  .map(
                    (match) => _PersonalBreedItem(
                      breed: match.breed,
                      caption: context.l10n.resultsMatch(match.percentage),
                      accent: AppColors.primary,
                      matchPercentage: match.percentage,
                    ),
                  )
                  .toList(),
              onBreedTapped: onBreedTapped,
            ),
          if (recentlyViewedBreeds.isNotEmpty) ...[
            const SizedBox(height: 24),
            _PersonalBreedSection(
              title: context.l10n.exploreRecentlyViewed,
              source: 'explore_recently_viewed',
              items: recentlyViewedBreeds
                  .map(
                    (breed) => _PersonalBreedItem(
                      breed: breed,
                      caption: context.l10n.exploreViewDetails,
                    ),
                  )
                  .toList(),
              onBreedTapped: onBreedTapped,
            ),
          ],
          if (savedBreeds.isNotEmpty) ...[
            const SizedBox(height: 24),
            _PersonalBreedSection(
              title: context.l10n.exploreSavedBreeds,
              source: 'explore_saved_breeds',
              items: savedBreeds
                  .take(6)
                  .map(
                    (breed) => _PersonalBreedItem(
                      breed: breed,
                      caption: context.l10n.exploreSaved,
                      icon: Icons.favorite,
                      accent: AppColors.error,
                    ),
                  )
                  .toList(),
              onBreedTapped: onBreedTapped,
            ),
          ],
        ],
      ),
    );
  }
}

class _PersonalBreedSection extends StatelessWidget {
  const _PersonalBreedSection({
    required this.title,
    required this.items,
    required this.onBreedTapped,
    required this.source,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<_PersonalBreedItem> items;
  final Future<void> Function(
    Breed breed, {
    int matchPercentage,
    String source,
  })
  onBreedTapped;
  final String source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isDark
                        ? AppColors.textDarkSecondary
                        : AppColors.textLightSecondary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return _PersonalBreedCard(
                item: item,
                onTap: () => onBreedTapped(
                  item.breed,
                  matchPercentage: item.matchPercentage,
                  source: source,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PersonalBreedItem {
  const _PersonalBreedItem({
    required this.breed,
    required this.caption,
    this.icon,
    this.accent,
    this.matchPercentage = 0,
  });

  final Breed breed;
  final String caption;
  final IconData? icon;
  final Color? accent;
  final int matchPercentage;
}

class _PersonalBreedCard extends StatelessWidget {
  const _PersonalBreedCard({required this.item, required this.onTap});

  final _PersonalBreedItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = item.accent ?? AppColors.primary;

    return SizedBox(
      width: 172,
      child: Material(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DogImage(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                  imageUrl: item.breed.imageUrlEndpoint,
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: 172,
                  useHero: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.breed.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (item.icon != null) ...[
                          Icon(item.icon, size: 12, color: accent),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            item.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreEmptyState extends StatelessWidget {
  const _ExploreEmptyState({
    required this.searchQuery,
    required this.filterLabels,
    required this.onClear,
  });

  final String searchQuery;
  final List<String> filterLabels;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final detailColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;
    final activeCriteria = [
      if (searchQuery.isNotEmpty)
        context.l10n.exploreSearchCriterion(searchQuery),
      ...filterLabels,
    ];

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Dogi(
              mood: DogiMood.curious,
              screen: 'explore',
              contextName: 'explore_empty',
              size: 120,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.exploreNoResults,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.exploreNoResultsDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: detailColor),
            ),
            if (activeCriteria.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: activeCriteria
                    .map(
                      (criterion) => Chip(
                        label: Text(criterion),
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(context.l10n.exploreClearSearchAndFilters),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreLoadError extends StatelessWidget {
  const _ExploreLoadError({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Dogi(
              mood: DogiMood.confused,
              screen: 'explore',
              contextName: 'recoverable_error',
              size: 120,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.exploreLoadFailed,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.exploreLoadFailedDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: detailColor),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
