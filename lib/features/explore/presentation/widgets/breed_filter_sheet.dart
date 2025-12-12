import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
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
            'Filtr breeds',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilterSizeChips(
            currentSize: tempFilter.value.size,
            onSizeSelected: (newSize) {
              if (newSize == null) {
                tempFilter.value = BreedFilter(
                  minProtectiveness: tempFilter.value.minProtectiveness,
                  maxEnergy: tempFilter.value.maxEnergy,
                );
              } else {
                tempFilter.value = tempFilter.value.copyWith(size: newSize);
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
                  size: tempFilter.value.size,
                );
              } else {
                tempFilter.value = tempFilter.value.copyWith(
                  minProtectiveness: val.toInt(),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          FilterSliderSection(
            title: 'Max energy level',
            value: tempFilter.value.maxEnergy?.toDouble() ?? 5,
            max: 5,
            label: tempFilter.value.maxEnergy?.toString() ?? '',
            onChanged: (val) {
              if (val == 5) {
                tempFilter.value = BreedFilter(
                  minProtectiveness: tempFilter.value.minProtectiveness,
                  size: tempFilter.value.size,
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
                  child: const Text('Clear'),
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

class FilterSizeChips extends StatelessWidget {
  const FilterSizeChips({
    required this.currentSize,
    required this.onSizeSelected,
    super.key,
  });
  final int? currentSize;
  final ValueChanged<int?> onSizeSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const sizes = {'Small': 1, 'Medium': 3, 'Large': 5};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Size', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: sizes.keys.map((size) {
            final isSelected = currentSize == sizes[size];

            return ChoiceChip(
              label: Text(size),
              selected: isSelected,
              onSelected: (selected) {
                onSizeSelected(selected ? sizes[size] : null);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}

class FilterSliderSection extends StatelessWidget {
  const FilterSliderSection({
    required this.title,
    required this.value,
    required this.max,
    required this.label,
    required this.onChanged,
    super.key,
  });
  final String title;
  final double value;
  final double max;
  final String label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          max: max,
          divisions: max.toInt(),
          label: label,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
