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
      breedId: map['breedId'] as String? ?? map['breed_id'] as String? ?? '',
      breedName:
          map['breedName'] as String? ?? map['breed_name'] as String? ?? '',
      matchPercentage:
          (map['score'] as num?)?.toInt() ??
          (map['matchPercentage'] as num?)?.toInt() ??
          (map['match_percentage'] as num?)?.toInt() ??
          0,
      strengths: List<String>.from(
        map['reasons'] as List<dynamic>? ??
            map['strengths'] as List<dynamic>? ??
            const [],
      ),
      warnings: List<String>.from(
        map['warnings'] as List<dynamic>? ?? const [],
      ),
      passesAllHardConstraints:
          map['passesAllHardConstraints'] as bool? ??
          map['passes_all_hard_constraints'] as bool? ??
          true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'breedId': breedId,
      'breedName': breedName,
      'matchPercentage': matchPercentage,
      'strengths': strengths,
      'warnings': warnings,
      'passesAllHardConstraints': passesAllHardConstraints,
    };
  }
}
