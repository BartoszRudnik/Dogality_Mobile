import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

class BreedSpecsModel extends BreedSpecs {
  const BreedSpecsModel({
    required super.energyLevel,
    required super.size,
    required super.trainability,
    required super.barkingLevel,
    required super.groomingNeeds,
    required super.coldTolerance,
    required super.heatTolerance,
    required super.kidsFriendly,
    required super.independenceLevel,
    required super.protectiveness,
    super.hypoallergenic = false,
  });

  factory BreedSpecsModel.fromJson(Map<String, dynamic> json) {
    return BreedSpecsModel(
      energyLevel: (json['energy_level'] as num?)?.toInt() ?? 3,
      size: (json['size'] as num?)?.toInt() ?? 3,
      trainability: (json['trainability'] as num?)?.toInt() ?? 3,
      barkingLevel: (json['barking_level'] as num?)?.toInt() ?? 3,
      groomingNeeds: (json['grooming_needs'] as num?)?.toInt() ?? 3,
      coldTolerance: (json['cold_tolerance'] as num?)?.toInt() ?? 3,
      heatTolerance: (json['heat_tolerance'] as num?)?.toInt() ?? 3,
      kidsFriendly: (json['kids_friendly'] as num?)?.toInt() ?? 3,
      independenceLevel: (json['independence_level'] as num?)?.toInt() ?? 3,
      protectiveness: (json['protectiveness'] as num?)?.toInt() ?? 3,
      hypoallergenic: (json['hypoallergenic'] as bool?) ?? false,
    );
  }
}
