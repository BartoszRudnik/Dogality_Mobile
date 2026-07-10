import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_filter_cubit.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_list_cubit.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_empty_state.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_error_view.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_filter_bar.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_offer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdoptionListScreen extends StatelessWidget {
  const AdoptionListScreen({this.initialFilter, super.key});

  final AdoptionFilter? initialFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adopt a Dog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          BlocBuilder<AdoptionFilterCubit, AdoptionFilterState>(
            builder: (context, filterState) {
              if (filterState.filter.isEmpty) return const SizedBox.shrink();
              return AdoptionFilterBar(
                filter: filterState.filter,
                onClear: () async {
                  context.read<AdoptionFilterCubit>().resetFilter();
                  await context.read<AdoptionListCubit>().load(const AdoptionFilter.empty());
                },
              );
            },
          ),
          Expanded(
            child: BlocBuilder<AdoptionListCubit, AdoptionListState>(
              builder: (context, state) {
                if (state is AdoptionListLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is AdoptionListError) {
                  return AdoptionErrorView(message: state.message);
                }
                if (state is AdoptionListLoaded) {
                  if (state.offers.isEmpty) {
                    return AdoptionEmptyState(
                      onResetFilter: () async {
                        context.read<AdoptionFilterCubit>().resetFilter();
                        await context.read<AdoptionListCubit>().load(const AdoptionFilter.empty());
                      },
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels >= notification.metrics.maxScrollExtent - 200) {
                        context.read<AdoptionListCubit>().loadMore().ignore();
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: () => context.read<AdoptionListCubit>().refresh(),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.offers.length + (state.isLoadingMore ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index == state.offers.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          return AdoptionOfferCard(offer: state.offers[index]);
                        },
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showFilterSheet(BuildContext context) async {
    final filterCubit = context.read<AdoptionFilterCubit>();
    final listCubit = context.read<AdoptionListCubit>();
    final initial = filterCubit.state.filter;

    final result = await showModalBottomSheet<AdoptionFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _AdoptionFilterSheet(initialFilter: initial),
    );

    if (!context.mounted || result == null) return;

    filterCubit.updateFilter(result);
    await listCubit.load(result);
  }
}

class _AdoptionFilterSheet extends StatefulWidget {
  const _AdoptionFilterSheet({required this.initialFilter});

  final AdoptionFilter initialFilter;

  @override
  State<_AdoptionFilterSheet> createState() => _AdoptionFilterSheetState();
}

class _AdoptionFilterSheetState extends State<_AdoptionFilterSheet> {
  static const _availableTemperaments = [
    'Friendly',
    'Calm',
    'Playful',
    'Independent',
    'Protective',
    'Energetic',
  ];

  late final TextEditingController _cityController;
  late final TextEditingController _regionController;

  String? _city;
  String? _region;
  DogSize? _size;
  int? _maxAgeYears;
  late List<String> _temperamentTags;

  @override
  void initState() {
    super.initState();
    final f = widget.initialFilter;
    _city = f.city;
    _region = f.region;
    _size = f.size;
    _maxAgeYears = f.maxAgeYears;
    _temperamentTags = List.of(f.temperamentTags);
    _cityController = TextEditingController(text: _city ?? '');
    _regionController = TextEditingController(text: _region ?? '');
  }

  @override
  void dispose() {
    _cityController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  AdoptionFilter get _currentFilter => AdoptionFilter(
    city: _city,
    region: _region,
    breedTag: widget.initialFilter.breedTag,
    size: _size,
    maxAgeYears: _maxAgeYears,
    temperamentTags: _temperamentTags,
  );

  void _resetAll() {
    setState(() {
      _city = null;
      _region = null;
      _size = null;
      _maxAgeYears = null;
      _temperamentTags = [];
      _cityController.clear();
      _regionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Filters',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: _resetAll,
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text('Location', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'City',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _city = value.trim().isEmpty ? null : value.trim();
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _regionController,
              decoration: const InputDecoration(
                labelText: 'Region',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                _region = value.trim().isEmpty ? null : value.trim();
              },
            ),
            const SizedBox(height: 20),

            Text('Size', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DogSize.values.map((size) {
                final isSelected = _size == size;
                return ChoiceChip(
                  label: Text(_sizeLabel(size)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _size = selected ? size : null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            Text('Max age (years)', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: (_maxAgeYears ?? 15).toDouble(),
                    max: 15,
                    divisions: 15,
                    label: _maxAgeYears == null ? 'Any' : '$_maxAgeYears',
                    onChanged: (value) {
                      setState(() {
                        _maxAgeYears = value.round();
                      });
                    },
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    _maxAgeYears == null ? 'Any' : '$_maxAgeYears',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            if (_maxAgeYears != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _maxAgeYears = null),
                  child: const Text('Clear age limit'),
                ),
              ),
            const SizedBox(height: 12),

            Text('Temperament', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableTemperaments.map((tag) {
                final isSelected = _temperamentTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _temperamentTags = [..._temperamentTags, tag];
                      } else {
                        _temperamentTags = _temperamentTags.where((t) => t != tag).toList();
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_currentFilter),
                child: const Text('Apply filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _sizeLabel(DogSize size) {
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
