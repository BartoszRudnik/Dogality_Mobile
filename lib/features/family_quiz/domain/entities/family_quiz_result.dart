import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizResult extends Equatable {
  const FamilyQuizResult({
    required this.sessionId,
    required this.matches,
    required this.conflicts,
    required this.participantCount,
    required this.generatedAt,
  });

  final String sessionId;
  final List<FamilyQuizBreedMatch> matches;
  final List<FamilyQuizConflict> conflicts;
  final int participantCount;
  final DateTime generatedAt;

  @override
  List<Object?> get props => [
    sessionId,
    matches,
    conflicts,
    participantCount,
    generatedAt,
  ];
}
