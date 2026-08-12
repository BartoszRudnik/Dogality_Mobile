import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/widgets/filter_size_chips.dart';
import 'package:dogality/features/explore/presentation/widgets/filter_slider_section.dart';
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Filter breeds',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilterSizeChips(
            currentSizeFilter: tempFilter.value.sizeFilter,
            onSizeSelected: (newSize) {
              if (newSize == null) {
                tempFilter.value = BreedFilter(
                  minProtectiveness: tempFilter.value.minProtectiveness,
                  maxEnergy: tempFilter.value.maxEnergy,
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
            title: 'Min protectiveness level',
            value: tempFilter.value.minProtectiveness?.toDouble() ?? 0,
            max: 5,
            label: tempFilter.value.minProtectiveness?.toString() ?? '',
            onChanged: (val) {
              if (val == 0) {
                tempFilter.value = BreedFilter(
                  maxEnergy: tempFilter.value.maxEnergy,
                  sizeFilter: tempFilter.value.sizeFilter,
                );
              } else {
                tempFilter.value = tempFilter.value.copyWith(
                  minProtectiveness: val.toInt(),
                );
              }
            },
          ),
          const Divider(height: 32),
          FilterSliderSection(
            title: 'Max energy level',
            value: tempFilter.value.maxEnergy?.toDouble() ?? 0,
            max: 5,
            label: tempFilter.value.maxEnergy?.toString() ?? '',
            onChanged: (val) {
              if (val == 0) {
                tempFilter.value = BreedFilter(
                  minProtectiveness: tempFilter.value.minProtectiveness,
                  sizeFilter: tempFilter.value.sizeFilter,
                );
              } else {
                tempFilter.value = tempFilter.value.copyWith(
                  maxEnergy: val.toInt(),
                );
              }
            },
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    contextCubit.clearFilters();
                    Navigator.pop(context);
                  },
                  child: const Text('Clear filters'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    contextCubit.updateFilter(tempFilter.value);
                    Navigator.pop(context);
                  },
                  child: const Text('Show results'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
