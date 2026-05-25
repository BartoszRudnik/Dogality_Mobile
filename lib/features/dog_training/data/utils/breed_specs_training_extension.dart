import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

extension BreedSpecsTrainingX on BreedSpecs {
  int? valueForTrainingKey(String key) {
    switch (key) {
      case 'energy_level':
        return energyLevel;
      case 'size':
        return size;
      case 'trainability':
        return trainability;
      case 'barking_level':
        return barkingLevel;
      case 'grooming_needs':
        return groomingNeeds;
      case 'cold_tolerance':
        return coldTolerance;
      case 'heat_tolerance':
        return heatTolerance;
      case 'kids_friendly':
        return kidsFriendly;
      case 'independence_level':
        return independenceLevel;
      case 'protectiveness':
        return protectiveness;
      case 'hypoallergenic':
        return hypoallergenic ? 1 : 0;
      default:
        return null;
    }
  }
}
