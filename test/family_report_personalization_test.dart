import 'package:dogality/features/family_quiz/domain/entities/family_quiz_breed_match.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_report_personalization.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const match = FamilyQuizBreedMatch(
    breedId: 'maltese',
    breedName: 'Maltese',
    matchPercentage: 92,
    strengths: ['Works in a small home'],
    warnings: ['Needs regular grooming'],
    passesAllHardConstraints: true,
  );
  const conflict = FamilyQuizConflict(
    code: 'activity_level',
    title: 'Activity level',
    description: 'Family members have different activity expectations.',
    severity: FamilyQuizConflictSeverity.medium,
  );
  final result = FamilyQuizResult(
    sessionId: 'session-1',
    participantCount: 2,
    matches: const [match],
    conflicts: const [conflict],
    generatedAt: DateTime(2026),
  );
  final session = FamilyQuizSession(
    id: 'session-1',
    code: 'AB12CD',
    hostDeviceId: 'device-1',
    status: FamilyQuizSessionStatus.completed,
    questionSetVersion: 'v1',
    participants: [
      FamilyQuizParticipant(
        id: 'participant-1',
        sessionId: 'session-1',
        deviceId: 'device-1',
        displayName: 'Anna',
        status: FamilyQuizParticipantStatus.completed,
        answers: const {
          'living_space': 1,
          'activity_level': 1,
          'kids': false,
        },
        joinedAt: DateTime(2026),
      ),
      FamilyQuizParticipant(
        id: 'participant-2',
        sessionId: 'session-1',
        deviceId: 'device-2',
        displayName: 'Chris',
        status: FamilyQuizParticipantStatus.completed,
        answers: const {
          'living_space': 5,
          'activity_level': 5,
          'kids': true,
        },
        joinedAt: DateTime(2026),
      ),
    ],
    createdAt: DateTime(2026),
    expiresAt: DateTime(2026, 1, 2),
  );

  test('builds a safe consensus profile without participant identity', () {
    final profile = FamilyReportPersonalization.fromFamilyResult(
      session: session,
      result: result,
      match: match,
    );

    expect(profile.userAnswers, {
      'living_space': 1,
      'activity_level': 3,
      'kids': true,
    });
    expect(profile.matchReasons, contains('2 family members considered'));
    expect(profile.warnings, contains(conflict.description));
    expect(profile.toRequestPayload()['decisionContext'], 'family');
    expect(profile.toRequestPayload()['participantCount'], 2);
    expect(profile.toRequestPayload().toString(), isNot(contains('Anna')));
    expect(profile.toRequestPayload().toString(), isNot(contains('Chris')));
  });
}
