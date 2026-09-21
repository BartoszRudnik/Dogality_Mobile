import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/utils/explore_filter_localization.dart';
import 'package:dogality/features/explore/presentation/widgets/filter_size_chips.dart';
import 'package:dogality/features/explore/presentation/widgets/filter_slider_section.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class BreedFilterSheet extends HookWidget {
  const BreedFilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contextCubit = context.read<ExploreCubit>();

    final initialFilter = useMemoized(() {
      final state = contextCubit.state;
      return state is ExploreLoaded ? state.filter : const BreedFilter();
    });

    final tempFilter = useState<BreedFilter>(initialFilter);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.exploreFilterBreeds,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  Text(
                    context.l10n.exploreQuickPicks,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: BreedQuickFilter.values.map((filter) {
                      final isSelected = tempFilter.value.quickFilters.contains(
                        filter,
                      );
                      return FilterChip(
                        label: Text(
                          filter.localizedLabel(context),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: isSelected ? Colors.white : null,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.secondary,
                        checkmarkColor: Colors.white,
                        onSelected: (selected) {
                          tempFilter.value = tempFilter.value.withQuickFilter(
                            filter,
                            enabled: selected,
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const Divider(height: 32),
                  FilterSizeChips(
                    currentSizeFilter: tempFilter.value.sizeFilter,
                    onSizeSelected: (newSize) {
                      if (newSize == null) {
                        tempFilter.value = BreedFilter(
                          maxEnergy: tempFilter.value.maxEnergy,
                          quickFilters: tempFilter.value.quickFilters,
                          sort: tempFilter.value.sort,
                        );
                      } else {
                        tempFilter.value = tempFilter.value.copyWith(
                          sizeFilter: newSize,
                        );
                      }
                    },
                  ),
                  const Divider(height: 32),
                  FilterSliderSection(
                    title: context.l10n.exploreEnergyLevel,
                    value: tempFilter.value.maxEnergy?.toDouble() ?? 0,
                    max: 5,
                    label: tempFilter.value.maxEnergy == null
                        ? context.l10n.exploreAny
                        : context.l10n.exploreEnergyUpTo(
                            tempFilter.value.maxEnergy!,
                          ),
                    onChanged: (val) {
                      if (val == 0) {
                        tempFilter.value = BreedFilter(
                          sizeFilter: tempFilter.value.sizeFilter,
                          quickFilters: tempFilter.value.quickFilters,
                          sort: tempFilter.value.sort,
                        );
                      } else {
                        tempFilter.value = tempFilter.value.copyWith(
                          maxEnergy: val.toInt(),
                        );
                      }
                    },
                  ),
                  const Divider(height: 32),
                  Text(
                    context.l10n.exploreSortBy,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: BreedSort.values.map((sort) {
                      final isSelected = tempFilter.value.sort == sort;
                      return ChoiceChip(
                        label: Text(
                          sort.localizedLabel(context),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: isSelected ? Colors.white : null,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.secondary,
                        checkmarkColor: Colors.white,
                        onSelected: (selected) {
                          if (selected) {
                            tempFilter.value = tempFilter.value.copyWith(
                              sort: sort,
                            );
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      contextCubit.clearFilters();
                      Navigator.pop(context);
                    },
                    child: Text(context.l10n.exploreClearFilters),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      contextCubit.updateFilter(tempFilter.value);
                      Navigator.pop(context);
                    },
                    child: Text(context.l10n.exploreShowResults),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
