import 'dart:async';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';
import 'package:dogality/features/family_quiz/domain/usecases/create_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/get_family_quiz_participant_progress.dart';
import 'package:dogality/features/family_quiz/domain/usecases/join_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/manage_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/mark_family_quiz_participant_started.dart';
import 'package:dogality/features/family_quiz/domain/usecases/submit_family_quiz_answers.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFamilyQuizRepository extends Mock implements FamilyQuizRepository {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

void main() {
  late _MockFamilyQuizRepository repository;
  late _MockAnalyticsService analytics;
  late FamilyQuizSessionCubit cubit;

  final now = DateTime.utc(2026, 8, 13);
  final participant = FamilyQuizParticipant(
    id: 'participant-1',
    sessionId: 'session-1',
    displayName: 'Host',
    status: FamilyQuizParticipantStatus.joined,
    joinedAt: now,
  );
  final watchedSession = FamilyQuizSession(
    id: 'session-1',
    code: 'ABC123',
    hostDeviceId: '',
    status: FamilyQuizSessionStatus.waiting,
    questionSetVersion: 'v1',
    participants: [participant],
    createdAt: now,
    expiresAt: now.add(const Duration(hours: 12)),
  );

  setUp(() {
    repository = _MockFamilyQuizRepository();
    analytics = _MockAnalyticsService();
    when(analytics.logFamilyQuizJoinStarted).thenAnswer((_) async {});
    when(analytics.logFamilyQuizJoinSucceeded).thenAnswer((_) async {});

    cubit = FamilyQuizSessionCubit(
      createSession: CreateFamilyQuizSession(repository: repository),
      joinSession: JoinFamilyQuizSession(repository: repository),
      watchSession: WatchFamilyQuizSession(repository: repository),
      submitAnswers: SubmitFamilyQuizAnswers(repository: repository),
      getParticipantProgress: GetFamilyQuizParticipantProgress(
        repository: repository,
      ),
      markStarted: MarkFamilyQuizParticipantStarted(repository: repository),
      manageSession: ManageFamilyQuizSession(repository: repository),
      analyticsService: analytics,
    );
  });

  tearDown(() => cubit.close());

  Future<void> joinAsReturningHost() async {
    when(
      () => repository.joinSession(
        sessionCode: any(named: 'sessionCode'),
        deviceId: any(named: 'deviceId'),
        displayName: any(named: 'displayName'),
      ),
    ).thenAnswer(
      (_) async => watchedSession.copyWith(
        currentParticipantId: participant.id,
        currentParticipantIsHost: true,
      ),
    );
    when(
      () => repository.watchSession(
        sessionId: watchedSession.id,
        deviceId: 'user-1',
      ),
    ).thenAnswer((_) => Stream.value(watchedSession));

    await cubit.joinWithCode(
      sessionCode: 'abc123',
      deviceId: 'user-1',
      displayName: 'Host',
    );
    await Future<void>.delayed(Duration.zero);
  }

  test('restores the host role when the host rejoins by code', () async {
    await joinAsReturningHost();

    final state = cubit.state as FamilyQuizSessionLobby;
    expect(state.role, FamilyQuizSessionRole.host);
  });

  test('restores the lobby after a recoverable host action fails', () async {
    await joinAsReturningHost();
    when(
      () => repository.closeJoining(sessionId: watchedSession.id),
    ).thenThrow(Exception('offline'));
    final emitted = <FamilyQuizSessionState>[];
    final subscription = cubit.stream.listen(emitted.add);

    await cubit.closeJoining();
    await Future<void>.delayed(Duration.zero);

    expect(emitted, hasLength(3));
    expect(
      (emitted.first as FamilyQuizSessionLobby).isUpdatingJoining,
      isTrue,
    );
    expect(emitted[1], isA<FamilyQuizSessionError>());
    expect(
      (emitted.last as FamilyQuizSessionLobby).isUpdatingJoining,
      isFalse,
    );
    await subscription.cancel();
  });

  test(
    'shows joining update progress and ignores duplicate host taps',
    () async {
      await joinAsReturningHost();
      final completion = Completer<void>();
      when(
        () => repository.closeJoining(sessionId: watchedSession.id),
      ).thenAnswer((_) => completion.future);

      final request = cubit.closeJoining();

      expect(
        (cubit.state as FamilyQuizSessionLobby).isUpdatingJoining,
        isTrue,
      );

      await cubit.closeJoining();
      verify(
        () => repository.closeJoining(sessionId: watchedSession.id),
      ).called(1);

      completion.complete();
      await request;

      expect(
        (cubit.state as FamilyQuizSessionLobby).isUpdatingJoining,
        isFalse,
      );
    },
  );

  test('lets the host reopen joining after it was closed', () async {
    final closedSession = watchedSession.copyWith(joiningClosed: true);
    when(
      () => repository.joinSession(
        sessionCode: any(named: 'sessionCode'),
        deviceId: any(named: 'deviceId'),
        displayName: any(named: 'displayName'),
      ),
    ).thenAnswer(
      (_) async => closedSession.copyWith(
        currentParticipantId: participant.id,
        currentParticipantIsHost: true,
      ),
    );
    when(
      () => repository.watchSession(
        sessionId: closedSession.id,
        deviceId: 'user-1',
      ),
    ).thenAnswer((_) => Stream.value(closedSession));
    when(
      () => repository.reopenJoining(sessionId: closedSession.id),
    ).thenAnswer((_) async {});

    await cubit.joinWithCode(
      sessionCode: 'abc123',
      deviceId: 'user-1',
      displayName: 'Host',
    );
    await Future<void>.delayed(Duration.zero);
    await cubit.reopenJoining();

    verify(
      () => repository.reopenJoining(sessionId: closedSession.id),
    ).called(1);
  });

  test('shows a clear message when the host removes the participant', () async {
    final sessionController = StreamController<FamilyQuizSession>();
    when(
      () => repository.joinSession(
        sessionCode: any(named: 'sessionCode'),
        deviceId: any(named: 'deviceId'),
        displayName: any(named: 'displayName'),
      ),
    ).thenAnswer(
      (_) async => watchedSession.copyWith(
        currentParticipantId: participant.id,
        currentParticipantIsHost: true,
      ),
    );
    when(
      () => repository.watchSession(
        sessionId: watchedSession.id,
        deviceId: 'user-1',
      ),
    ).thenAnswer((_) => sessionController.stream);

    await cubit.joinWithCode(
      sessionCode: 'abc123',
      deviceId: 'user-1',
      displayName: 'Host',
    );
    sessionController.add(watchedSession);
    await Future<void>.delayed(Duration.zero);

    sessionController.add(watchedSession.copyWith(participants: const []));
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, isA<FamilyQuizSessionError>());
    expect(
      (cubit.state as FamilyQuizSessionError).message,
      'You were removed from this family session by the host.',
    );
    await sessionController.close();
  });
}
