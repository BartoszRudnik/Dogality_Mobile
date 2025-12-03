import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/page/breed_comparison_page.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_header.dart';
import 'package:dogality/features/explore/presentation/widgets/explore_screen_list.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExploreCubit, ExploreState>(
      builder: (context, state) {
        final isSelectionMode =
            (state is ExploreLoaded) && state.isSelectionMode;
        final selectedCount = (state is ExploreLoaded)
            ? state.selectedIds.length
            : 0;
        final theme = Theme.of(context);

        return Scaffold(
          floatingActionButton: (isSelectionMode && selectedCount == 2)
              ? FloatingActionButton.extended(
                  onPressed: () async {
                    final cubit = context.read<ExploreCubit>()
                      ..logComparison().ignore();

                    final selectedBreeds = cubit.getSelectedBreeds();

                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BreedComparisonPage(
                          breedA: selectedBreeds[0],
                          breedB: selectedBreeds[1],
                        ),
                        settings: const RouteSettings(
                          name: 'BreedComparisonPage',
                        ),
                      ),
                    );
                  },
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.white,
                  icon: const Icon(
                    Icons.compare_arrows,
                    color: Colors.white,
                  ),
                  label: Text(
                    'Compare Now',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                )
              : null,
          body: SafeArea(
            child: Column(
              children: [
                ExploreScreenHeader(
                  isSelectionMode: isSelectionMode,
                  count: selectedCount,
                ),
                Expanded(child: ExploreScreenList(state: state)),
              ],
            ),
          ),
        );
      },
    );
  }
}
