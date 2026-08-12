import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class FilterSizeChips extends StatelessWidget {
  const FilterSizeChips({
    required this.currentSizeFilter,
    required this.onSizeSelected,
    super.key,
  });
  final BreedSizeFilter? currentSizeFilter;
  final ValueChanged<BreedSizeFilter?> onSizeSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const sizes = BreedSizeFilter.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Size', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: sizes.map((size) {
            final isSelected = currentSizeFilter == size;

            return ChoiceChip(
              label: Text(
                size.label,
                style: isSelected
                    ? const TextStyle(color: AppColors.surfaceLight)
                    : null,
              ),
              checkmarkColor: AppColors.surfaceLight,
              selected: isSelected,
              onSelected: (selected) {
                onSizeSelected(selected ? size : null);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
