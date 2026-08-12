import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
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

      if (loadedState.filteredBreeds.isEmpty) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: _ExploreEmptyState(
            searchQuery: loadedState.searchQuery,
            filterLabels: loadedState.filter.labels,
            onClear: context.read<ExploreCubit>().clearSearchAndFilters,
          ),
        );
      }

      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final breed = loadedState.filteredBreeds[index];
              final isSelected = loadedState.selectedIds.contains(breed.id);
              final isSelectionMode = loadedState.isSelectionMode;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GestureDetector(
                  onTap: () async {
                    if (isSelectionMode) {
                      context.read<ExploreCubit>().toggleBreedSelection(
                        breed.id,
                      );
                    } else {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BreedDetailsPage(
                            breed: breed,
                            matchPercentage: 0,
                          ),
                          settings: const RouteSettings(
                            name: 'BreedDetailsPage',
                          ),
                        ),
                      );
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected ? selectedBgColor : cardBaseColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? selectedBorderColor : borderColor,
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
                                Text(
                                  breed.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: _cardTraits(breed)
                                      .map(
                                        (trait) => _BreedTraitChip(
                                          label: trait,
                                        ),
                                      )
                                      .toList(),
                                ),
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
      );
    }
    return const SizedBox.shrink();
  }

  List<String> _cardTraits(Breed breed) {
    final size = switch (breed.specs.size) {
      <= 2 => 'Small',
      3 => 'Medium',
      _ => 'Large',
    };
    final energy = switch (breed.specs.energyLevel) {
      <= 2 => 'Low energy',
      3 => 'Moderate energy',
      _ => 'High energy',
    };
    final lifestyleTrait = breed.specs.kidsFriendly >= 4
        ? 'Family-friendly'
        : breed.specs.trainability >= 4
        ? 'Easy to train'
        : breed.specs.groomingNeeds <= 2
        ? 'Low grooming'
        : breed.specs.barkingLevel <= 2
        ? 'Quieter'
        : 'Independent';

    return [size, energy, lifestyleTrait];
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
      if (searchQuery.isNotEmpty) 'Search: “$searchQuery”',
      ...filterLabels,
    ];

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: detailColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No breeds match these filters',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search or broaden your filters.',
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
              label: const Text('Clear search and filters'),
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
            Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: detailColor,
            ),
            const SizedBox(height: 16),
            Text(
              'We couldn’t load breeds',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: detailColor),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
