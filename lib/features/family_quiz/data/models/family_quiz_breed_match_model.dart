import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';

class FamilyQuizBreedMatchModel extends FamilyQuizBreedMatch {
  const FamilyQuizBreedMatchModel({
    required super.breedId,
    required super.breedName,
    required super.matchPercentage,
    required super.strengths,
    required super.warnings,
    required super.passesAllHardConstraints,
  });

  factory FamilyQuizBreedMatchModel.fromMap(Map<String, dynamic> map) {
    return FamilyQuizBreedMatchModel(
      breedId: map['breed_id'] as String? ?? '',
      breedName: map['breed_name'] as String? ?? '',
      matchPercentage: (map['match_percentage'] as num?)?.toInt() ?? 0,
      strengths: List<String>.from(map['strengths'] as List<dynamic>? ?? const []),
      warnings: List<String>.from(map['warnings'] as List<dynamic>? ?? const []),
      passesAllHardConstraints: map['passes_all_hard_constraints'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'breed_id': breedId,
      'breed_name': breedName,
      'match_percentage': matchPercentage,
      'strengths': strengths,
      'warnings': warnings,
      'passes_all_hard_constraints': passesAllHardConstraints,
    };
  }
}
