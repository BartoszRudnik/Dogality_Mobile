import 'package:equatable/equatable.dart';

class FamilyQuizBreedMatch extends Equatable {
  const FamilyQuizBreedMatch({
    required this.breedId,
    required this.matchPercent,
    required this.strengths,
    required this.warnings,
    required this.passesAllHardConstraints,
  });
  final String breedId;
  final double matchPercent;
  final List<String> strengths;
  final List<String> warnings;
  final bool passesAllHardConstraints;

  @override
  List<Object?> get props => [
    breedId,
    matchPercent,
    strengths,
    warnings,
    passesAllHardConstraints,
  ];
}
