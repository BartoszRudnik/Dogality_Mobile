import 'package:equatable/equatable.dart';

class BreedSpecs extends Equatable {
  final int energyLevel;
  final int size;
  final int trainability;
  final int barkingLevel;
  final int groomingNeeds;
  final int coldTolerance;
  final int heatTolerance;
  final int kidsFriendly;
  final int independenceLevel;

  const BreedSpecs({
    required this.energyLevel,
    required this.size,
    required this.trainability,
    required this.barkingLevel,
    required this.groomingNeeds,
    required this.coldTolerance,
    required this.heatTolerance,
    required this.kidsFriendly,
    required this.independenceLevel,
  });

  BreedSpecs copyWith({
    int? energyLevel,
    int? size,
    int? trainability,
    int? barkingLevel,
    int? groomingNeeds,
    int? coldTolerance,
    int? heatTolerance,
    int? kidsFriendly,
    int? independenceLevel,
  }) {
    return BreedSpecs(
      energyLevel: energyLevel ?? this.energyLevel,
      size: size ?? this.size,
      trainability: trainability ?? this.trainability,
      barkingLevel: barkingLevel ?? this.barkingLevel,
      groomingNeeds: groomingNeeds ?? this.groomingNeeds,
      coldTolerance: coldTolerance ?? this.coldTolerance,
      heatTolerance: heatTolerance ?? this.heatTolerance,
      kidsFriendly: kidsFriendly ?? this.kidsFriendly,
      independenceLevel: independenceLevel ?? this.independenceLevel,
    );
  }

  factory BreedSpecs.fromJson(Map<String, dynamic> json) => BreedSpecs(
    energyLevel: (json['energy_level'] as num?)?.toInt() ?? 3,
    size: (json['size'] as num?)?.toInt() ?? 3,
    trainability: (json['trainability'] as num?)?.toInt() ?? 3,
    barkingLevel: (json['barking_level'] as num?)?.toInt() ?? 3,
    groomingNeeds: (json['grooming_needs'] as num?)?.toInt() ?? 3,
    coldTolerance: (json['cold_tolerance'] as num?)?.toInt() ?? 3,
    heatTolerance: (json['heat_tolerance'] as num?)?.toInt() ?? 3,
    kidsFriendly: (json['kids_friendly'] as num?)?.toInt() ?? 3,
    independenceLevel: (json['independence_level'] as num?)?.toInt() ?? 3,
  );

  Map<String, dynamic> toJson() => {
    'energy_level': energyLevel,
    'size': size,
    'trainability': trainability,
    'barking_level': barkingLevel,
    'grooming_needs': groomingNeeds,
    'cold_tolerance': coldTolerance,
    'heat_tolerance': heatTolerance,
    'kids_friendly': kidsFriendly,
    'independence_level': independenceLevel,
  };

  @override
  List<Object?> get props => [
    energyLevel,
    size,
    trainability,
    barkingLevel,
    groomingNeeds,
    coldTolerance,
    heatTolerance,
    kidsFriendly,
    independenceLevel,
  ];
}
