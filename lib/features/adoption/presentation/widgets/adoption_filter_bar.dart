import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:flutter/material.dart';

class AdoptionFilterBar extends StatelessWidget {
  const AdoptionFilterBar({
    required this.filter,
    required this.onClear,
    super.key,
  });

  final AdoptionFilter filter;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final chips = <String>[
      if (filter.breedTag != null) 'Rasa: ${filter.breedTag}',
      if (filter.city != null) 'Miasto: ${filter.city}',
      if (filter.region != null) 'Region: ${filter.region}',
      if (filter.size != null) 'Rozmiar: ${filter.size!.name}',
      if (filter.maxAgeYears != null) 'Max wiek: ${filter.maxAgeYears} l.',
      ...filter.temperamentTags.map((t) => t),
    ];

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => Chip(
                label: Text(chips[i], style: const TextStyle(fontSize: 12)),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            tooltip: 'Wyczyść filtry',
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}
