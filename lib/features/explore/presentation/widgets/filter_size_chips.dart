import 'package:flutter/material.dart';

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
