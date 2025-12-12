import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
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

    final cardBaseColor = isDark ? AppColors.surfaceDark : Colors.white;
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
      final errorState = state as ExploreError;

      return SliverFillRemaining(
        child: Center(child: Text(errorState.message)),
      );
    }

    if (state is ExploreLoaded) {
      final loadedState = state as ExploreLoaded;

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
                            width: 70,
                            height: 70,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            child: Text(
                              breed.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        if (!isSelectionMode)
                          Padding(
                            padding: const EdgeInsets.only(right: 16),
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
}
