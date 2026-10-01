import 'package:dogality/features/family_quiz/data/models/family_quiz_participant_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_participant_progress_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_result_model.dart';
import 'package:dogality/features/family_quiz/data/models/family_quiz_session_model.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('does not expose private participant fields in the client model', () {
    final participant = FamilyQuizParticipantModel.fromMap(
      const {
        'id': 'participant-1',
        'displayName': 'Anna',
        'status': 'completed',
        // These are deliberately ignored to make a stale document harmless
        // after the backend privacy migration.
        'deviceId': 'firebase-user-id',
        'answers': {'kids': true},
      },
      sessionId: 'session-1',
    );

    expect(participant.id, 'participant-1');
    expect(participant.displayName, 'Anna');
    expect(participant.isCompleted, isTrue);
    expect(participant.toString(), isNot(contains('firebase-user-id')));
    expect(participant.toString(), isNot(contains('kids')));
  });

  test('does not expose an aggregate answer profile in the public result', () {
    final result = FamilyQuizResultModel.fromMap(const {
      'participantCount': 2,
      'aggregateProfile': {
        'living_space': 1,
        'kids': true,
      },
      'matches': <Object?>[],
      'conflicts': <Object?>[],
    });

    expect(result.toMap().containsKey('aggregateProfile'), isFalse);
  });

  test('uses the session document ID for legacy results without one', () {
    final result = FamilyQuizResultModel.fromMap(
      const {
        'participantCount': 2,
        'matches': <Object?>[],
        'conflicts': <Object?>[],
      },
      fallbackSessionId: 'session-1',
    );

    expect(result.sessionId, 'session-1');
    expect(result.scoringVersion, 1);
  });

  test('new family result scoring version round-trips safely', () {
    final result = FamilyQuizResultModel.fromMap(const {
      'sessionId': 'session-2',
      'scoringVersion': 2,
      'participantCount': 2,
      'matches': <Object?>[],
      'conflicts': <Object?>[],
    });

    expect(result.scoringVersion, 2);
    expect(FamilyQuizResultModel.fromMap(result.toMap()).scoringVersion, 2);
  });

  test('legacy family match keeps its saved score under scoring v1', () {
    final result = FamilyQuizResultModel.fromMap(const {
      'sessionId': 'older-session',
      'participantCount': 2,
      'matches': [
        {'breedId': 'breed-1', 'breedName': 'Breed', 'score': 94},
      ],
      'conflicts': <Object?>[],
    });

    expect(result.scoringVersion, 1);
    expect(result.matches.single.matchPercentage, 94);
  });

  test('restores only the current participant progress and role', () {
    final progress = FamilyQuizParticipantProgressModel.fromMap(const {
      'currentQuestionIndex': 4,
      'answers': {'living_space': 1, 'dog_size': 3},
      'role': 'host',
    });

    expect(progress.currentQuestionIndex, 4);
    expect(progress.answers, {'living_space': 1, 'dog_size': 3});
    expect(progress.isHost, isTrue);
  });

  test('keeps the backend role when a host rejoins by code', () {
    final session = FamilyQuizSessionModel(
      id: 'session-1',
      code: 'ABC123',
      hostDeviceId: '',
      status: FamilyQuizSessionStatus.waiting,
      questionSetVersion: 'v1',
      participants: const [],
      createdAt: DateTime(2026),
      expiresAt: DateTime(2026, 1, 2),
      currentParticipantId: 'host-participant',
      currentParticipantIsHost: true,
    );

    expect(session.currentParticipantId, 'host-participant');
    expect(session.currentParticipantIsHost, isTrue);
  });
}
