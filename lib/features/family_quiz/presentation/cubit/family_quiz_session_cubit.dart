import 'dart:async';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/create_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/join_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/mark_family_quiz_participant_completed.dart';
import 'package:dogality/features/family_quiz/domain/usecases/mark_family_quiz_participant_started.dart';
import 'package:dogality/features/family_quiz/domain/usecases/submit_family_quiz_answers.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_family_quiz_session.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'family_quiz_session_state.dart';

class FamilyQuizSessionCubit extends Cubit<FamilyQuizSessionState> {
  FamilyQuizSessionCubit({
    required CreateFamilyQuizSession createSession,
    required JoinFamilyQuizSession joinSession,
    required WatchFamilyQuizSession watchSession,
    required SubmitFamilyQuizAnswers submitAnswers,
    required MarkFamilyQuizParticipantStarted markStarted,
    required MarkFamilyQuizParticipantCompleted markCompleted,
    required AnalyticsService analyticsService,
  }) : _createSession = createSession,
       _joinSession = joinSession,
       _watchSession = watchSession,
       _submitAnswers = submitAnswers,
       _markStarted = markStarted,
       _markCompleted = markCompleted,
       _analyticsService = analyticsService,
       super(const FamilyQuizSessionIdle());

  final CreateFamilyQuizSession _createSession;
  final JoinFamilyQuizSession _joinSession;
  final WatchFamilyQuizSession _watchSession;
  final SubmitFamilyQuizAnswers _submitAnswers;
  final MarkFamilyQuizParticipantStarted _markStarted;
  final MarkFamilyQuizParticipantCompleted _markCompleted;
  final AnalyticsService _analyticsService;

  StreamSubscription<FamilyQuizSession>? _sessionSubscription;

  Future<void> createAndHostSession({
    required String deviceId,
    required String displayName,
  }) async {
    if (isClosed) return;
    emit(const FamilyQuizSessionLoading());

    try {
      final session = await _createSession(
        hostDeviceId: deviceId,
        hostDisplayName: displayName,
        questionSetVersion: 'v1',
      );

      if (isClosed) return;

      unawaited(_analyticsService.logFamilyQuizSessionCreated());

      final participantId = _findParticipantId(session, deviceId);

      await _subscribeToSession(
        sessionId: session.id,
        participantId: participantId,
        deviceId: deviceId,
        role: FamilyQuizSessionRole.host,
      );
    } on Exception catch (e) {
      if (isClosed) return;
      emit(FamilyQuizSessionError(message: e.toString()));
    }
  }

  Future<void> joinWithCode({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  }) async {
    if (isClosed) return;
    emit(const FamilyQuizSessionLoading());

    final normalizedSessionCode = sessionCode.toUpperCase().trim();
    unawaited(
      _analyticsService.logFamilyQuizJoinStarted(
        sessionCode: normalizedSessionCode,
      ),
    );

    try {
      final session = await _joinSession(
        sessionCode: normalizedSessionCode,
        deviceId: deviceId,
        displayName: displayName,
      );

      if (isClosed) return;

      unawaited(
        _analyticsService.logFamilyQuizJoinSucceeded(
          sessionCode: normalizedSessionCode,
        ),
      );

      final participantId = _findParticipantId(session, deviceId);

      await _subscribeToSession(
        sessionId: session.id,
        participantId: participantId,
        deviceId: deviceId,
        role: FamilyQuizSessionRole.participant,
      );
    } on Exception catch (e) {
      if (isClosed) return;
      unawaited(
        _analyticsService.logFamilyQuizJoinFailed(
          sessionCode: normalizedSessionCode,
          errorType: e.runtimeType.toString(),
        ),
      );
      final message = _mapJoinError(e.toString());
      emit(FamilyQuizSessionError(message: message));
    }
  }

  Future<void> resumeSession({
    required String sessionId,
    required String deviceId,
  }) async {
    if (isClosed) return;
    emit(const FamilyQuizSessionLoading());

    try {
      await _subscribeToSession(
        sessionId: sessionId,
        participantId: '',
        deviceId: deviceId,
        role: FamilyQuizSessionRole.participant,
      );
    } on Exception catch (e) {
      if (isClosed) return;
      emit(FamilyQuizSessionError(message: e.toString()));
    }
  }

  Future<void> startMyQuiz() async {
    final current = state;
    if (current is! FamilyQuizSessionLobby) return;
    if (isClosed) return;

    try {
      await _markStarted(
        sessionId: current.session.id,
        participantId: current.participantId,
      );

      if (isClosed) return;

      unawaited(
        _analyticsService.logFamilyQuizStarted(
          role: current.role.name,
        ),
      );

      emit(
        FamilyQuizSessionInProgress(
          session: current.session,
          participantId: current.participantId,
          role: current.role,
          currentQuestionIndex: 0,
          answers: const {},
        ),
      );
    } on Exception catch (e) {
      if (isClosed) return;
      emit(FamilyQuizSessionError(message: e.toString()));
    }
  }

  Future<void> answerQuestion({
    required String questionId,
    required Object answer,
  }) async {
    final current = state;
    if (current is! FamilyQuizSessionInProgress) return;
    if (isClosed) return;

    final updatedAnswers = Map<String, dynamic>.from(current.answers)
      ..[questionId] = answer;

    if (current.isLastQuestion) {
      if (isClosed) return;

      await _submitAndComplete(
        answers: updatedAnswers,
        session: current.session,
        participantId: current.participantId,
        role: current.role,
      );
    } else {
      if (isClosed) return;
      emit(
        current.copyWith(
          currentQuestionIndex: current.currentQuestionIndex + 1,
          answers: updatedAnswers,
        ),
      );
    }
  }

  void goBack() {
    final current = state;
    if (current is! FamilyQuizSessionInProgress) return;
    if (current.currentQuestionIndex == 0) return;
    if (isClosed) return;

    emit(
      current.copyWith(
        currentQuestionIndex: current.currentQuestionIndex - 1,
      ),
    );
  }

  Future<void> leaveSession() async {
    await _sessionSubscription?.cancel();
    _sessionSubscription = null;

    if (isClosed) return;
    emit(const FamilyQuizSessionIdle());
  }

  Future<void> _subscribeToSession({
    required String sessionId,
    required String participantId,
    required String deviceId,
    required FamilyQuizSessionRole role,
  }) async {
    await _sessionSubscription?.cancel();

    if (isClosed) return;

    _sessionSubscription =
        _watchSession(sessionId: sessionId, deviceId: deviceId).listen(
          (session) {
            if (isClosed) return;

            try {
              final resolvedParticipantId = _resolveParticipantId(
                session: session,
                participantId: participantId,
                deviceId: deviceId,
              );

              _handleIncomingSession(
                session: session,
                participantId: resolvedParticipantId,
                role: role,
              );
            } on Exception catch (e) {
              if (isClosed) return;
              emit(FamilyQuizSessionError(message: e.toString()));
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (isClosed) return;
            emit(FamilyQuizSessionError(message: error.toString()));
          },
        );
  }

  String _resolveParticipantId({
    required FamilyQuizSession session,
    required String participantId,
    required String deviceId,
  }) {
    final exactMatch = session.participants.where((p) => p.id == participantId);
    if (exactMatch.isNotEmpty) {
      return exactMatch.first.id;
    }

    return _findParticipantId(session, deviceId);
  }

  void _handleIncomingSession({
    required FamilyQuizSession session,
    required String participantId,
    required FamilyQuizSessionRole role,
  }) {
    if (isClosed) return;

    final participant = session.participants.firstWhere(
      (p) => p.id == participantId,
      orElse: () => throw StateError(
        'Participant with id $participantId not found in session.',
      ),
    );

    final current = state;

    if (session.status == FamilyQuizSessionStatus.expired) {
      emit(const FamilyQuizSessionExpired());
      return;
    }

    if (session.status == FamilyQuizSessionStatus.completed &&
        session.result != null) {
      emit(
        FamilyQuizSessionCompleted(
          session: session,
          participantId: participantId,
          role: role,
          result: session.result!,
        ),
      );
      return;
    }

    if (session.status == FamilyQuizSessionStatus.analyzing) {
      emit(
        FamilyQuizSessionAnalyzing(
          session: session,
          participantId: participantId,
          role: role,
        ),
      );
      return;
    }

    if (participant.status == FamilyQuizParticipantStatus.completed) {
      emit(
        FamilyQuizSessionWaitingForOthers(
          session: session,
          participantId: participantId,
          role: role,
        ),
      );
      return;
    }

    if (current is FamilyQuizSessionInProgress) {
      emit(current.copyWith(session: session));
      return;
    }

    if (participant.status == FamilyQuizParticipantStatus.started) {
      emit(
        FamilyQuizSessionInProgress(
          session: session,
          participantId: participantId,
          role: role,
          currentQuestionIndex: current is FamilyQuizSessionInProgress
              ? current.currentQuestionIndex
              : 0,
          answers: current is FamilyQuizSessionInProgress
              ? current.answers
              : const {},
        ),
      );
      return;
    }

    emit(
      FamilyQuizSessionLobby(
        session: session,
        participantId: participantId,
        role: role,
      ),
    );
  }

  Future<void> _submitAndComplete({
    required Map<String, dynamic> answers,
    required FamilyQuizSession session,
    required String participantId,
    required FamilyQuizSessionRole role,
  }) async {
    if (isClosed) return;

    try {
      emit(
        FamilyQuizSessionAnalyzing(
          session: session,
          participantId: participantId,
          role: role,
        ),
      );

      await _submitAnswers(
        sessionId: session.id,
        participantId: participantId,
        deviceId: session.participants
            .firstWhere((p) => p.id == participantId)
            .deviceId,
        answers: answers,
      );

      if (isClosed) return;

      await _markCompleted(
        sessionId: session.id,
        participantId: participantId,
      );

      if (isClosed) return;

      unawaited(
        _analyticsService.logFamilyQuizCompleted(
          role: role.name,
          participantCount: session.participants.length,
        ),
      );
    } on Exception catch (e) {
      if (isClosed) return;
      emit(FamilyQuizSessionError(message: e.toString()));
    }
  }

  String _findParticipantId(FamilyQuizSession session, String deviceId) {
    return session.participants
        .firstWhere(
          (p) => p.deviceId == deviceId,
          orElse: () => throw StateError(
            'Participant with deviceId $deviceId not found in session.',
          ),
        )
        .id;
  }

  String _mapJoinError(String rawError) {
    if (rawError.contains('not-found')) {
      return 'Session not found. Please check the code and try again.';
    }
    if (rawError.contains('deadline-exceeded')) {
      return 'This session has expired.';
    }
    if (rawError.contains('failed-precondition')) {
      return 'This session has already started and cannot be joined.';
    }
    if (rawError.contains('already-exists')) {
      return 'You are already in this session.';
    }
    return 'An error occurred. Please check your connection and try again.';
  }

  @override
  Future<void> close() async {
    await _sessionSubscription?.cancel();
    _sessionSubscription = null;
    return super.close();
  }
}
