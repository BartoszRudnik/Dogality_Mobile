import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/presentation/utils/adoption_localization.dart';
import 'package:dogality/l10n/l10n.dart';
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
          label: context.l10n.adoptionFilterBreed(filter.breedTag!),
          onDeleted: () => onFilterChanged(
            filter.copyWith(breedTag: null),
          ),
        ),
      if (filter.city != null)
        _FilterChipData(
          label: context.l10n.adoptionFilterCity(filter.city!),
          onDeleted: () => onFilterChanged(
            filter.copyWith(city: null),
          ),
        ),
      if (filter.region != null)
        _FilterChipData(
          label: context.l10n.adoptionFilterRegion(filter.region!),
          onDeleted: () => onFilterChanged(
            filter.copyWith(region: null),
          ),
        ),
      if (filter.size != null)
        _FilterChipData(
          label: context.l10n.adoptionFilterSize(
            filter.size!.localizedLabel(context),
          ),
          onDeleted: () => onFilterChanged(
            filter.copyWith(size: null),
          ),
        ),
      if (filter.maxAgeYears != null)
        _FilterChipData(
          label: context.l10n.adoptionFilterMaxAge(filter.maxAgeYears!),
          onDeleted: () => onFilterChanged(
            filter.copyWith(maxAgeYears: null),
          ),
        ),
      ...filter.temperamentTags.map(
        (tag) => _FilterChipData(
          label: localizedTemperamentTag(context, tag),
          onDeleted: () => onFilterChanged(
            filter.copyWith(
              temperamentTags: filter.temperamentTags
                  .where((t) => t != tag)
                  .toList(),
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
            tooltip: context.l10n.adoptionClearFilters,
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
