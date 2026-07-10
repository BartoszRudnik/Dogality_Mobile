import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class AdoptionFilterSheet extends HookWidget {
  const AdoptionFilterSheet({
    required this.initialFilter,
    super.key,
  });

  final AdoptionFilter initialFilter;

  static const availableTemperaments = [
    'Friendly',
    'Calm',
    'Playful',
    'Independent',
    'Protective',
    'Energetic',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final cityController = useTextEditingController(text: initialFilter.city ?? '');
    final regionController = useTextEditingController(text: initialFilter.region ?? '');

    final city = useState<String?>(initialFilter.city);
    final region = useState<String?>(initialFilter.region);
    final size = useState<DogSize?>(initialFilter.size);
    final maxAgeYears = useState<int?>(initialFilter.maxAgeYears);
    final temperamentTags = useState<List<String>>(List.of(initialFilter.temperamentTags));

    AdoptionFilter buildFilter() {
      return AdoptionFilter(
        city: city.value,
        region: region.value,
        breedTag: initialFilter.breedTag,
        size: size.value,
        maxAgeYears: maxAgeYears.value,
        temperamentTags: temperamentTags.value,
      );
    }

    void resetAll() {
      city.value = null;
      region.value = null;
      size.value = null;
      maxAgeYears.value = null;
      temperamentTags.value = [];
      cityController.clear();
      regionController.clear();
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Filter dogs',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            Text(
              'Location',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: 'City',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                final trimmed = value.trim();
                city.value = trimmed.isEmpty ? null : trimmed;
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: regionController,
              decoration: const InputDecoration(
                labelText: 'Region',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                final trimmed = value.trim();
                region.value = trimmed.isEmpty ? null : trimmed;
              },
            ),

            const Divider(height: 32),

            Text(
              'Size',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DogSize.values.map((dogSize) {
                return ChoiceChip(
                  label: Text(_sizeLabel(dogSize)),
                  selected: size.value == dogSize,
                  onSelected: (selected) {
                    size.value = selected ? dogSize : null;
                  },
                );
              }).toList(),
            ),

            const Divider(height: 32),

            Text(
              'Max age (years)',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: (maxAgeYears.value ?? 15).toDouble(),
                    max: 15,
                    divisions: 15,
                    label: maxAgeYears.value == null ? 'Any' : '${maxAgeYears.value}',
                    onChanged: (value) {
                      maxAgeYears.value = value.round();
                    },
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    maxAgeYears.value == null ? 'Any' : '${maxAgeYears.value}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            if (maxAgeYears.value != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => maxAgeYears.value = null,
                  child: const Text('Clear age limit'),
                ),
              ),

            const Divider(height: 32),

            Text(
              'Temperament',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: availableTemperaments.map((tag) {
                final isSelected = temperamentTags.value.contains(tag);

                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      temperamentTags.value = [...temperamentTags.value, tag];
                    } else {
                      temperamentTags.value = temperamentTags.value.where((t) => t != tag).toList();
                    }
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: resetAll,
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(buildFilter()),
                    child: const Text('Apply filters'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _sizeLabel(DogSize size) {
    switch (size) {
      case DogSize.small:
        return 'Small';
      case DogSize.medium:
        return 'Medium';
      case DogSize.large:
        return 'Large';
      case DogSize.giant:
        return 'Giant';
    }
  }
}
