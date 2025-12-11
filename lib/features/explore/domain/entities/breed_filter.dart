import 'package:equatable/equatable.dart';

class BreedFilter extends Equatable {
  const BreedFilter({
    this.minProtectiveness,
    this.maxEnergy,
    this.size,
  });
  final int? minProtectiveness;
  final int? maxEnergy;
  final int? size;

  BreedFilter copyWith({
    int? minProtectiveness,
    int? maxEnergy,
    int? size,
  }) {
    return BreedFilter(
      minProtectiveness: minProtectiveness ?? this.minProtectiveness,
      maxEnergy: maxEnergy ?? this.maxEnergy,
      size: size ?? this.size,
    );
  }

  bool get isActive =>
      minProtectiveness != null || maxEnergy != null || size != null;

  @override
  List<Object?> get props => [minProtectiveness, maxEnergy, size];
}
