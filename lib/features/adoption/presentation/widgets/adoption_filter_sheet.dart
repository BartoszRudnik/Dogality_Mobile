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

    final tempFilter = useState<AdoptionFilter>(initialFilter);

    final cityController = useTextEditingController(
      text: initialFilter.city ?? '',
    );
    final regionController = useTextEditingController(
      text: initialFilter.region ?? '',
    );

    void resetAll() {
      tempFilter.value = const AdoptionFilter.empty();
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
                tempFilter.value = tempFilter.value.copyWith(
                  city: trimmed.isEmpty ? null : trimmed,
                );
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
                tempFilter.value = tempFilter.value.copyWith(
                  region: trimmed.isEmpty ? null : trimmed,
                );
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
                  selected: tempFilter.value.size == dogSize,
                  onSelected: (selected) {
                    tempFilter.value = tempFilter.value.copyWith(
                      size: selected ? dogSize : null,
                    );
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
                    value: (tempFilter.value.maxAgeYears ?? 15).toDouble(),
                    max: 15,
                    divisions: 15,
                    label: tempFilter.value.maxAgeYears == null ? 'Any' : '${tempFilter.value.maxAgeYears}',
                    onChanged: (value) {
                      tempFilter.value = tempFilter.value.copyWith(
                        maxAgeYears: value.round(),
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    tempFilter.value.maxAgeYears == null ? 'Any' : '${tempFilter.value.maxAgeYears}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            if (tempFilter.value.maxAgeYears != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    tempFilter.value = tempFilter.value.copyWith(
                      maxAgeYears: null,
                    );
                  },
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
                final isSelected = tempFilter.value.temperamentTags.contains(tag);

                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  onSelected: (selected) {
                    final currentTags = tempFilter.value.temperamentTags;

                    tempFilter.value = tempFilter.value.copyWith(
                      temperamentTags: selected ? [...currentTags, tag] : currentTags.where((t) => t != tag).toList(),
                    );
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
                    onPressed: () => Navigator.of(context).pop(tempFilter.value),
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
