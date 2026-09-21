import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/page/breed_comparison_page.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_list.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_sliver_app_bar.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocaleCubit, LocaleState>(
      listenWhen: (previous, current) =>
          previous.selectedLocale != current.selectedLocale ||
          previous.enabledLocales != current.enabledLocales,
      listener: (context, _) {
        context.read<ExploreCubit>().reloadForLocale().ignore();
      },
      child: BlocBuilder<ExploreCubit, ExploreState>(
        builder: (context, state) {
          final isSelectionMode =
              (state is ExploreLoaded) && state.isSelectionMode;
          final selectedCount = (state is ExploreLoaded)
              ? state.selectedIds.length
              : 0;
          final searchQuery = (state is ExploreLoaded) ? state.searchQuery : '';
          final filter = (state is ExploreLoaded)
              ? state.filter
              : const BreedFilter();
          final theme = Theme.of(context);

          return Scaffold(
            floatingActionButton: (isSelectionMode && selectedCount == 2)
                ? FloatingActionButton.extended(
                    onPressed: () async {
                      final cubit = context.read<ExploreCubit>()
                        ..logComparison().ignore();

                      final selectedBreeds = cubit.getSelectedBreeds();

                      cubit.completeComparisonSelection();

                      final shouldChangeBreeds = await Navigator.of(context)
                          .push<bool>(
                            MaterialPageRoute<bool>(
                              builder: (_) => BreedComparisonPage(
                                breedA: selectedBreeds[0],
                                breedB: selectedBreeds[1],
                              ),
                              settings: const RouteSettings(
                                name: 'BreedComparisonPage',
                              ),
                            ),
                          );

                      if (shouldChangeBreeds ?? false) {
                        cubit.startComparisonSelection();
                      }
                    },
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    icon: const Icon(
                      Icons.compare_arrows,
                      color: Colors.white,
                    ),
                    label: Text(
                      context.l10n.exploreCompareNow,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  )
                : null,
            body: CustomScrollView(
              slivers: [
                ExploreScreenSliverAppBar(
                  isSelectionMode: isSelectionMode,
                  count: selectedCount,
                  searchQuery: searchQuery,
                  filter: filter,
                ),
                ExploreScreenList(state: state),
              ],
            ),
          );
        },
      ),
    );
  }
}
