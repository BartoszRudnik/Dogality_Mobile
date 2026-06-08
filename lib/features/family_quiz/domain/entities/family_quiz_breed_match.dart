import 'package:equatable/equatable.dart';

class FamilyQuizBreedMatch extends Equatable {
  const FamilyQuizBreedMatch({
    required this.breedId,
    required this.breedName,
    required this.matchPercentage,
    required this.strengths,
    required this.warnings,
    required this.passesAllHardConstraints,
  });

  final String breedId;
  final String breedName;
  final int matchPercentage;
  final List<String> strengths;
  final List<String> warnings;
  final bool passesAllHardConstraints;

  bool get hasWarnings => warnings.isNotEmpty;

  @override
  List<Object?> get props => [
    breedId,
    breedName,
    matchPercentage,
    strengths,
    warnings,
    passesAllHardConstraints,
  ];
}
