import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:flutter/material.dart';

class AdoptionFilterBar extends StatelessWidget {
  const AdoptionFilterBar({
    required this.filter,
    required this.onClear,
    required this.onFilterChanged,
    super.key,
  });

  final AdoptionFilter filter;
  final VoidCallback onClear;
  final ValueChanged<AdoptionFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final chips = <_FilterChipData>[
      if (filter.breedTag != null)
        _FilterChipData(
          label: 'Breed: ${filter.breedTag}',
          onDeleted: () => onFilterChanged(
            filter.copyWith(breedTag: null),
          ),
        ),
      if (filter.city != null)
        _FilterChipData(
          label: 'City: ${filter.city}',
          onDeleted: () => onFilterChanged(
            filter.copyWith(city: null),
          ),
        ),
      if (filter.region != null)
        _FilterChipData(
          label: 'Region: ${filter.region}',
          onDeleted: () => onFilterChanged(
            filter.copyWith(region: null),
          ),
        ),
      if (filter.size != null)
        _FilterChipData(
          label: 'Size: ${filter.size!.name}',
          onDeleted: () => onFilterChanged(
            filter.copyWith(size: null),
          ),
        ),
      if (filter.maxAgeYears != null)
        _FilterChipData(
          label: 'Max age: ${filter.maxAgeYears} years',
          onDeleted: () => onFilterChanged(
            filter.copyWith(maxAgeYears: null),
          ),
        ),
      ...filter.temperamentTags.map(
        (tag) => _FilterChipData(
          label: tag,
          onDeleted: () => onFilterChanged(
            filter.copyWith(
              temperamentTags: filter.temperamentTags.where((t) => t != tag).toList(),
            ),
          ),
        ),
      ),
    ];

    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => InputChip(
                label: Text(
                  chips[i].label,
                  style: const TextStyle(fontSize: 12),
                ),
                visualDensity: VisualDensity.compact,
                onDeleted: chips[i].onDeleted,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            tooltip: 'Clear filters',
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}

class _FilterChipData {
  const _FilterChipData({
    required this.label,
    required this.onDeleted,
  });

  final String label;
  final VoidCallback onDeleted;
}
