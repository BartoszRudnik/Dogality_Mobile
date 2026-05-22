import 'package:flutter/material.dart';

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
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
