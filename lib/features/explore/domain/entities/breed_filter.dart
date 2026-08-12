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

class BreedFilter extends Equatable {
  const BreedFilter({
    this.minProtectiveness,
    this.maxEnergy,
    this.sizeFilter,
  });
  final int? minProtectiveness;
  final int? maxEnergy;
  final BreedSizeFilter? sizeFilter;

  BreedFilter copyWith({
    int? minProtectiveness,
    int? maxEnergy,
    BreedSizeFilter? sizeFilter,
  }) {
    return BreedFilter(
      minProtectiveness: minProtectiveness ?? this.minProtectiveness,
      maxEnergy: maxEnergy ?? this.maxEnergy,
      sizeFilter: sizeFilter ?? this.sizeFilter,
    );
  }

  bool get isActive =>
      minProtectiveness != null || maxEnergy != null || sizeFilter != null;

  List<String> get labels => [
    if (sizeFilter != null) '${sizeFilter!.label} size',
    if (maxEnergy != null) 'Energy up to $maxEnergy/5',
    if (minProtectiveness != null) 'Protectiveness $minProtectiveness+/5',
  ];

  @override
  List<Object?> get props => [minProtectiveness, maxEnergy, sizeFilter];
}
