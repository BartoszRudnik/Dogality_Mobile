class BreedSpecs {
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
    required this.protectiveness,
    this.hypoallergenic = false,
  });
  
  final int energyLevel;
  final int size;
  final int trainability;
  final int barkingLevel;
  final int groomingNeeds;
  final int coldTolerance;
  final int heatTolerance;
  final int kidsFriendly;
  final int independenceLevel;
  final int protectiveness;
  final bool hypoallergenic;
}
