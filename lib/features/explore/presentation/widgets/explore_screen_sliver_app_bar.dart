import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_filter_sheet.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExploreScreenSliverAppBar extends StatelessWidget {
  const ExploreScreenSliverAppBar({
    required this.isSelectionMode,
    required this.count,
    super.key,
  });

  final bool isSelectionMode;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.secondary;
    const cancelColor = AppColors.error;
    const actionColor = AppColors.primary;
    final searchFillColor = isDark
        ? Colors.grey[800]
        : AppColors.backgroundLight;

    return SliverAppBar(
      pinned: true,
      floating: true,
      snap: true,
      expandedHeight: isSelectionMode ? 100.0 : 120.0,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsets.only(
          left: 16,
          bottom: 64,
        ),
        title: Text(
          'Dogopedia',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: TextButton.icon(
              onPressed: () =>
                  context.read<ExploreCubit>().toggleSelectionMode(),
              icon: Icon(
                isSelectionMode ? Icons.close : Icons.compare_arrows,
                size: 20,
                color: isSelectionMode ? cancelColor : actionColor,
              ),
              label: Text(
                isSelectionMode ? 'Cancel ($count/2)' : 'Compare',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isSelectionMode ? cancelColor : actionColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: isSelectionMode
                    ? cancelColor.withValues(alpha: 0.1)
                    : actionColor.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),

          color: isDark ? AppColors.surfaceDark : Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isSelectionMode)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: TextField(
                          onChanged: (value) => context
                              .read<ExploreCubit>()
                              .searchBreeds(value),
                          style: theme.textTheme.bodyMedium,
                          textAlignVertical: TextAlignVertical
                              .center, // Centrowanie tekstu
                          decoration: InputDecoration(
                            hintText: 'Search breeds...',
                            hintStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.grey,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: searchFillColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: BlocBuilder<ExploreCubit, ExploreState>(
                        builder: (context, state) {
                          final isFilterActive =
                              state is ExploreLoaded &&
                              state.filter.isActive;

                          return Badge(
                            isLabelVisible: isFilterActive,
                            smallSize: 8,
                            backgroundColor: Theme.of(context).primaryColor,
                            child: Icon(
                              Icons.tune_rounded,
                              color: isFilterActive
                                  ? Theme.of(context).primaryColor
                                  : (isDark
                                        ? Colors.white
                                        : Colors.grey[700]),
                            ),
                          );
                        },
                      ),
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useRootNavigator: true,
                        showDragHandle: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (_) {
                          return BlocProvider.value(
                            value: context.read<ExploreCubit>(),
                            child: const BreedFilterSheet(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              if (isSelectionMode)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: Text(
                    'Select exactly 2 breeds to compare.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
