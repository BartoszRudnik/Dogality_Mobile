import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_filter_sheet.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExploreScreenHeader extends StatelessWidget {
  const ExploreScreenHeader({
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

    final headerBg = isDark ? AppColors.surfaceDark : Colors.white;
    final textColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.secondary;
    final searchFillColor = isDark
        ? Colors.grey[800]
        : AppColors.backgroundLight;
    const cancelColor = AppColors.error;
    const actionColor = AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: headerBg,
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dogopedia',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              TextButton.icon(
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
            ],
          ),
          const SizedBox(height: 16),
          if (!isSelectionMode)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) =>
                        context.read<ExploreCubit>().searchBreeds(value),
                    style: theme.textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Search breeds...',
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.grey,
                      ),
                      filled: true,
                      fillColor: searchFillColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: BlocBuilder<ExploreCubit, ExploreState>(
                    builder: (context, state) {
                      final isFilterActive =
                          state is ExploreLoaded && state.filter.isActive;
                      return Badge(
                        isLabelVisible: isFilterActive,
                        smallSize: 8,
                        child: Icon(
                          Icons.tune_rounded,
                          color: isFilterActive
                              ? Theme.of(context).primaryColor
                              : null,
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
              padding: const EdgeInsets.only(top: 8),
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
    );
  }
}
