import 'package:dogality/features/family_quiz/data/models/family_quiz_breed_match_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_conflict_model.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';

class FamilyQuizResultModel extends FamilyQuizResult {
  const FamilyQuizResultModel({
    required super.sessionId,
    required super.participantCount,
    required super.matches,
    required super.conflicts,
    required super.generatedAt,
    super.scoringVersion,
  });

  factory FamilyQuizResultModel.fromMap(
    Map<String, dynamic> map, {
    String fallbackSessionId = '',
  }) {
    final storedSessionId = map['sessionId'] ?? map['session_id'];
    return FamilyQuizResultModel(
      scoringVersion: switch (map['scoringVersion'] ?? map['scoring_version']) {
        final int version when version >= 1 => version,
        _ => 1,
      },
      sessionId: storedSessionId is String && storedSessionId.trim().isNotEmpty
          ? storedSessionId
          : fallbackSessionId,
      participantCount:
          (map['participantCount'] as num?)?.toInt() ??
          (map['participant_count'] as num?)?.toInt() ??
          0,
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
          .where(_hasVisibleContent)
          .toList(),
      generatedAt:
          DateTime.tryParse(
            map['generatedAt'] as String? ??
                map['generated_at'] as String? ??
                '',
          ) ??
          DateTime.now(),
    );
  }

  static bool _hasVisibleContent(FamilyQuizConflict conflict) {
    return conflict.title.trim().isNotEmpty ||
        conflict.description.trim().isNotEmpty;
  }

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'scoringVersion': scoringVersion,
      'participantCount': participantCount,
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
      'generatedAt': generatedAt.toIso8601String(),
    };
  }
}
