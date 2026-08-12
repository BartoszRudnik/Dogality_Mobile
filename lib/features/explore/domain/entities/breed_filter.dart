import 'package:equatable/equatable.dart';

enum BreedSizeFilter {
  small,
  medium,
  large;

  String get label => switch (this) {
    BreedSizeFilter.small => 'Small',
    BreedSizeFilter.medium => 'Medium',
    BreedSizeFilter.large => 'Large',
  };

  bool matches(int size) => switch (this) {
    BreedSizeFilter.small => size <= 2,
    BreedSizeFilter.medium => size == 3,
    BreedSizeFilter.large => size >= 4,
  };
}

enum BreedQuickFilter {
  apartmentFriendly,
  familyFriendly,
  quiet,
  lowGrooming,
  easyToTrain,
  warmClimate,
  coldClimate;

  String get label => switch (this) {
    BreedQuickFilter.apartmentFriendly => 'Apartment-friendly',
    BreedQuickFilter.familyFriendly => 'Good with kids',
    BreedQuickFilter.quiet => 'Quieter',
    BreedQuickFilter.lowGrooming => 'Low grooming',
    BreedQuickFilter.easyToTrain => 'Easy to train',
    BreedQuickFilter.warmClimate => 'Warm weather',
    BreedQuickFilter.coldClimate => 'Cold weather',
  };
}

enum BreedSort {
  alphabetical,
  apartmentFriendly,
  beginnerFriendly,
  lowGrooming;

  String get label => switch (this) {
    BreedSort.alphabetical => 'A–Z',
    BreedSort.apartmentFriendly => 'Apartment-friendly',
    BreedSort.beginnerFriendly => 'Beginner-friendly',
    BreedSort.lowGrooming => 'Low grooming',
  };
}

class BreedFilter extends Equatable {
  const BreedFilter({
    this.maxEnergy,
    this.sizeFilter,
    this.quickFilters = const {},
    this.sort = BreedSort.alphabetical,
  });
  final int? maxEnergy;
  final BreedSizeFilter? sizeFilter;
  final Set<BreedQuickFilter> quickFilters;
  final BreedSort sort;

  BreedFilter copyWith({
    int? maxEnergy,
    BreedSizeFilter? sizeFilter,
    Set<BreedQuickFilter>? quickFilters,
    BreedSort? sort,
  }) {
    return BreedFilter(
      maxEnergy: maxEnergy ?? this.maxEnergy,
      sizeFilter: sizeFilter ?? this.sizeFilter,
      quickFilters: quickFilters ?? this.quickFilters,
      sort: sort ?? this.sort,
    );
  }

  BreedFilter withQuickFilter(
    BreedQuickFilter filter, {
    required bool enabled,
  }) {
    final updatedFilters = Set<BreedQuickFilter>.from(quickFilters);
    if (enabled) {
      updatedFilters.add(filter);
    } else {
      updatedFilters.remove(filter);
    }

    return copyWith(quickFilters: updatedFilters);
  }

  bool get isActive =>
      maxEnergy != null ||
      sizeFilter != null ||
      quickFilters.isNotEmpty ||
      sort != BreedSort.alphabetical;

  List<String> get labels => [
    if (sizeFilter != null) '${sizeFilter!.label} size',
    if (maxEnergy != null) 'Energy up to $maxEnergy/5',
    ...quickFilters.map((filter) => filter.label),
    if (sort != BreedSort.alphabetical) 'Sort: ${sort.label}',
  ];

  @override
  List<Object?> get props => [maxEnergy, sizeFilter, quickFilters, sort];
}
