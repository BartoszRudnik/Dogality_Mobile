import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/explore/presentation/utils/explore_filter_localization.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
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
        Text(context.l10n.exploreSize, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          children: sizes.map((size) {
            final isSelected = currentSizeFilter == size;

            return ChoiceChip(
              label: Text(
                size.localizedLabel(context),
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
