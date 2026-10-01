import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizResult extends Equatable {
  const FamilyQuizResult({
    required this.sessionId,
    required this.participantCount,
    required this.matches,
    required this.conflicts,
    required this.generatedAt,
    this.scoringVersion = 1,
  });

  final String sessionId;
  final int participantCount;
  final List<FamilyQuizBreedMatch> matches;
  final List<FamilyQuizConflict> conflicts;
  final DateTime generatedAt;
  final int scoringVersion;

  FamilyQuizBreedMatch? get topMatch => matches.isEmpty ? null : matches.first;

  bool get hasConflicts => conflicts.isNotEmpty;

  bool get hasMatches => matches.isNotEmpty;

  @override
  List<Object?> get props => [
    sessionId,
    participantCount,
    matches,
    conflicts,
    generatedAt,
    scoringVersion,
  ];
}
