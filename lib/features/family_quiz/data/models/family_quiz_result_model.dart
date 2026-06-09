import 'package:dogality/features/family_quiz/data/models/family_quiz_breed_match_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_conflict_model.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';

class FamilyQuizResultModel extends FamilyQuizResult {
  const FamilyQuizResultModel({
    required super.sessionId,
    required super.participantCount,
    required super.matches,
    required super.conflicts,
    required super.generatedAt,
  });

  factory FamilyQuizResultModel.fromMap(Map<String, dynamic> map) {
    return FamilyQuizResultModel(
      sessionId: map['session_id'] as String? ?? '',
      participantCount: (map['participant_count'] as num?)?.toInt() ?? 0,
      matches: (map['matches'] as List<dynamic>? ?? const [])
          .map(
            (item) => FamilyQuizBreedMatchModel.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      conflicts: (map['conflicts'] as List<dynamic>? ?? const [])
          .map(
            (item) => FamilyQuizConflictModel.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
      generatedAt: DateTime.tryParse(map['generated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'session_id': sessionId,
      'participant_count': participantCount,
      'matches': matches
          .map(
            (match) => FamilyQuizBreedMatchModel(
              breedId: match.breedId,
              breedName: match.breedName,
              matchPercentage: match.matchPercentage,
              strengths: match.strengths,
              warnings: match.warnings,
              passesAllHardConstraints: match.passesAllHardConstraints,
            ).toMap(),
          )
          .toList(),
      'conflicts': conflicts
          .map(
            (conflict) => FamilyQuizConflictModel(
              code: conflict.code,
              title: conflict.title,
              description: conflict.description,
              severity: conflict.severity,
            ).toMap(),
          )
          .toList(),
      'generated_at': generatedAt.toIso8601String(),
    };
  }
}
