import 'package:equatable/equatable.dart';

class BreedFilter extends Equatable {
  const BreedFilter({
    this.minProtectiveness,
    this.maxEnergy,
    this.sizeCategory,
  });
  final int? minProtectiveness;
  final int? maxEnergy;
  final String? sizeCategory;

  BreedFilter copyWith({
    int? minProtectiveness,
    int? maxEnergy,
    String? sizeCategory,
  }) {
    return BreedFilter(
      minProtectiveness: minProtectiveness ?? this.minProtectiveness,
      maxEnergy: maxEnergy ?? this.maxEnergy,
      sizeCategory: sizeCategory ?? this.sizeCategory,
    );
  }

  bool get isActive =>
      minProtectiveness != null ||
      maxEnergy != null ||
      sizeCategory != null;

  @override
  List<Object?> get props => [minProtectiveness, maxEnergy, sizeCategory];
}
