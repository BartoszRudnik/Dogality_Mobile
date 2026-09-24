import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/utils/explore_filter_localization.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_filter_sheet.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class ExploreScreenSliverAppBar extends HookWidget {
  const ExploreScreenSliverAppBar({
    required this.isSelectionMode,
    required this.count,
    required this.searchQuery,
    required this.filter,
    super.key,
  });

  final bool isSelectionMode;
  final int count;
  final String searchQuery;
  final BreedFilter filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compactActions =
        screenWidth < 380 || (screenWidth < 440 && textScale > 1.15);
    final searchController = useTextEditingController(text: searchQuery);

    useEffect(
      () {
        if (searchController.text != searchQuery) {
          searchController.value = TextEditingValue(
            text: searchQuery,
            selection: TextSelection.collapsed(offset: searchQuery.length),
          );
        }
        return null;
      },
      [searchQuery],
    );

    final textColor = isDark ? AppColors.textDarkPrimary : AppColors.secondary;
    const cancelColor = AppColors.error;
    const actionColor = AppColors.primary;
    final searchFillColor = isDark
        ? Colors.grey[800]
        : AppColors.backgroundLight;
    final hasDiscoverabilityContext = searchQuery.isNotEmpty || filter.isActive;
    final selectionSummary = [
      if (searchQuery.isNotEmpty)
        context.l10n.exploreSearchCriterion(searchQuery),
      ...filter.localizedLabels(context),
    ].join(' · ');

    return SliverAppBar(
      pinned: true,
      floating: true,
      snap: true,
      expandedHeight: isSelectionMode ? 132 : 120,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        expandedTitleScale: 1,
        titlePadding: EdgeInsets.only(
          left: 16,
          right: compactActions ? 72 : 190,
          bottom: 72,
        ),
        title: Text(
          context.l10n.exploreTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: compactActions ? 22 : 24,
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: compactActions
                ? IconButton.filledTonal(
                    tooltip: isSelectionMode
                        ? context.l10n.exploreCancelComparison(count)
                        : context.l10n.exploreCompare,
                    onPressed: () =>
                        context.read<ExploreCubit>().toggleSelectionMode(),
                    icon: Icon(
                      isSelectionMode ? Icons.close : Icons.compare_arrows,
                      color: isSelectionMode ? cancelColor : actionColor,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: isSelectionMode
                          ? cancelColor.withValues(alpha: 0.1)
                          : actionColor.withValues(alpha: 0.1),
                    ),
                  )
                : TextButton.icon(
                    onPressed: () =>
                        context.read<ExploreCubit>().toggleSelectionMode(),
                    icon: Icon(
                      isSelectionMode ? Icons.close : Icons.compare_arrows,
                      size: 20,
                      color: isSelectionMode ? cancelColor : actionColor,
                    ),
                    label: Text(
                      isSelectionMode
                          ? context.l10n.exploreCancelComparison(count)
                          : context.l10n.exploreCompare,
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
        preferredSize: Size.fromHeight(isSelectionMode ? 92 : 60),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          child: isSelectionMode
              ? _SelectionModeSummary(
                  count: count,
                  summary: selectionSummary,
                  hasDiscoverabilityContext: hasDiscoverabilityContext,
                )
              : Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: TextField(
                          controller: searchController,
                          onChanged: context.read<ExploreCubit>().searchBreeds,
                          style: theme.textTheme.bodyMedium,
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: context.l10n.exploreSearchHint,
                            hintStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.grey,
                              size: 20,
                            ),
                            suffixIcon: searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: context.l10n.exploreClearSearch,
                                    onPressed: () => context
                                        .read<ExploreCubit>()
                                        .searchBreeds(''),
                                    icon: const Icon(Icons.close, size: 18),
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
                      tooltip: context.l10n.exploreFilterBreeds,
                      icon: Badge(
                        isLabelVisible: filter.isActive,
                        smallSize: 8,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Icon(
                          Icons.tune_rounded,
                          color: filter.isActive
                              ? Theme.of(context).primaryColor
                              : (isDark ? Colors.white : Colors.grey[700]),
                        ),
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
                        builder: (_) => BlocProvider.value(
                          value: context.read<ExploreCubit>(),
                          child: const BreedFilterSheet(),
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

class _SelectionModeSummary extends StatelessWidget {
  const _SelectionModeSummary({
    required this.count,
    required this.summary,
    required this.hasDiscoverabilityContext,
  });

  final int count;
  final String summary;
  final bool hasDiscoverabilityContext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          count == 0
              ? context.l10n.exploreSelectTwo
              : context.l10n.exploreSelectedCount(count),
          style: theme.textTheme.bodySmall?.copyWith(
            color: secondaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (hasDiscoverabilityContext) ...[
          const SizedBox(height: 6),
          Text(
            context.l10n.exploreShowing(summary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: secondaryColor),
          ),
        ],
      ],
    );
  }
}
