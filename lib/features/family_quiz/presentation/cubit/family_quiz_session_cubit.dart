import 'dart:async';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant_progress.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/create_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/get_family_quiz_participant_progress.dart';
import 'package:dogality/features/family_quiz/domain/usecases/join_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/manage_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/domain/usecases/mark_family_quiz_participant_started.dart';
import 'package:dogality/features/family_quiz/domain/usecases/submit_family_quiz_answers.dart';
import 'package:dogality/features/family_quiz/domain/usecases/watch_family_quiz_session.dart';
import 'package:dogality/features/family_quiz/presentation/constants/family_quiz_question_sets.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'family_quiz_session_state.dart';

class FamilyQuizSessionCubit extends Cubit<FamilyQuizSessionState> {
  FamilyQuizSessionCubit({
    required CreateFamilyQuizSession createSession,
    required JoinFamilyQuizSession joinSession,
    required WatchFamilyQuizSession watchSession,
    required SubmitFamilyQuizAnswers submitAnswers,
    required GetFamilyQuizParticipantProgress getParticipantProgress,
    required MarkFamilyQuizParticipantStarted markStarted,
    required ManageFamilyQuizSession manageSession,
    required AnalyticsService analyticsService,
  }) : _createSession = createSession,
       _joinSession = joinSession,
       _watchSession = watchSession,
       _submitAnswers = submitAnswers,
       _getParticipantProgress = getParticipantProgress,
       _markStarted = markStarted,
       _manageSession = manageSession,
       _analyticsService = analyticsService,
       super(const FamilyQuizSessionIdle());

  final CreateFamilyQuizSession _createSession;
  final JoinFamilyQuizSession _joinSession;
  final WatchFamilyQuizSession _watchSession;
  final SubmitFamilyQuizAnswers _submitAnswers;
  final GetFamilyQuizParticipantProgress _getParticipantProgress;
  final MarkFamilyQuizParticipantStarted _markStarted;
  final ManageFamilyQuizSession _manageSession;
  final AnalyticsService _analyticsService;

  StreamSubscription<FamilyQuizSession>? _sessionSubscription;
  String? _activeDeviceId;
  FamilyQuizParticipantProgress? _participantProgress;
  bool _isSavingAnswer = false;
  bool _isUpdatingJoining = false;

  Future<bool> createAndHostSession({
    required String deviceId,
    required String displayName,
  }) async {
    if (isClosed) return false;

    try {
      final session = await _createSession(
        hostDeviceId: deviceId,
        hostDisplayName: displayName,
        questionSetVersion: 'v1',
      );

      if (isClosed) return false;

      unawaited(_analyticsService.logFamilyQuizSessionCreated());

      final participantId = session.currentParticipantId;
      if (participantId == null || participantId.isEmpty) {
        throw StateError('Could not resolve your participant identity.');
      }

      await _subscribeToSession(
        sessionId: session.id,
        participantId: participantId,
        deviceId: deviceId,
        role: session.currentParticipantIsHost == false
            ? FamilyQuizSessionRole.participant
            : FamilyQuizSessionRole.host,
      );
      return true;
    } on Exception catch (e) {
      if (isClosed) return false;
      unawaited(
        _analyticsService.logFamilyQuizCreateFailed(
          errorType: e.runtimeType.toString(),
        ),
      );
      emit(FamilyQuizSessionError(message: e.toString()));
      return false;
    }
  }

  Future<bool> joinWithCode({
    required String sessionCode,
    required String deviceId,
    required String displayName,
  }) async {
    if (isClosed) return false;

    final normalizedSessionCode = sessionCode.toUpperCase().trim();
    unawaited(_analyticsService.logFamilyQuizJoinStarted());

    try {
      final session = await _joinSession(
        sessionCode: normalizedSessionCode,
        deviceId: deviceId,
        displayName: displayName,
      );

      if (isClosed) return false;

      unawaited(
        _analyticsService.logFamilyQuizJoinSucceeded(),
      );

      final participantId = session.currentParticipantId;
      if (participantId == null || participantId.isEmpty) {
        throw StateError('Could not resolve your participant identity.');
      }

      await _subscribeToSession(
        sessionId: session.id,
        participantId: participantId,
        deviceId: deviceId,
        role: session.currentParticipantIsHost == true
            ? FamilyQuizSessionRole.host
            : FamilyQuizSessionRole.participant,
      );
      return true;
    } on Exception catch (e) {
      if (isClosed) return false;
      unawaited(
        _analyticsService.logFamilyQuizJoinFailed(
          errorType: e.runtimeType.toString(),
        ),
      );
      final message = _mapJoinError(e.toString());
      emit(FamilyQuizSessionError(message: message));
      return false;
    }
  }

  Future<void> resumeSession({
    required String sessionId,
    required String participantId,
    required String deviceId,
  }) async {
    if (isClosed) return;
    emit(const FamilyQuizSessionLoading());

    try {
      final progress = await _getParticipantProgress(
        sessionId: sessionId,
        participantId: participantId,
      );

      if (isClosed) return;

      final role = progress.isHost
          ? FamilyQuizSessionRole.host
          : FamilyQuizSessionRole.participant;
      final questionIds = familyQuizQuestionIdsForHost(
        isHost: role == FamilyQuizSessionRole.host,
      );
      final normalizedProgress = FamilyQuizParticipantProgress(
        currentQuestionIndex: progress.currentQuestionIndex.clamp(
          0,
          questionIds.length,
        ),
        answers: Map<String, dynamic>.fromEntries(
          progress.answers.entries.where(
            (entry) => questionIds.contains(entry.key),
          ),
        ),
        isHost: progress.isHost,
      );

      await _subscribeToSession(
        sessionId: sessionId,
        participantId: participantId,
        deviceId: deviceId,
        role: role,
        participantProgress: normalizedProgress,
      );
      unawaited(_analyticsService.logFamilyQuizResumed(role: role.name));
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

      _participantProgress = FamilyQuizParticipantProgress(
        currentQuestionIndex: 0,
        answers: const {},
        isHost: current.role == FamilyQuizSessionRole.host,
      );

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
          questionIds: familyQuizQuestionIdsForHost(
            isHost: current.role == FamilyQuizSessionRole.host,
          ),
        ),
      );
    } on Exception catch (e) {
      if (isClosed) return;
      _emitRecoverableError(e, current);
    }
  }

  Future<bool> answerQuestion({
    required String questionId,
    required Object answer,
  }) async {
    final current = state;
    if (current is! FamilyQuizSessionInProgress ||
        isClosed ||
        _isSavingAnswer) {
      return false;
    }

    _isSavingAnswer = true;

    final updatedAnswers = Map<String, dynamic>.from(current.answers)
      ..[questionId] = answer;

    final nextQuestionIndex = current.currentQuestionIndex + 1;

    try {
      await _submitAnswers(
        sessionId: current.session.id,
        participantId: current.participantId,
        deviceId:
            _activeDeviceId ??
            (throw StateError('Missing authenticated participant identity.')),
        answers: updatedAnswers,
        currentQuestionIndex: nextQuestionIndex,
        questionCount: current.totalQuestions,
      );

      if (isClosed) return false;
      _participantProgress = FamilyQuizParticipantProgress(
        currentQuestionIndex: nextQuestionIndex,
        answers: updatedAnswers,
        isHost: current.role == FamilyQuizSessionRole.host,
      );
      unawaited(
        _analyticsService.logFamilyQuizQuestionAnswered(
          role: current.role.name,
          questionNumber: nextQuestionIndex,
        ),
      );
      if (current.isLastQuestion) {
        unawaited(
          _analyticsService.logFamilyQuizCompleted(
            role: current.role.name,
            participantCount: current.session.participants.length,
          ),
        );
        return true;
      }

      emit(
        current.copyWith(
          currentQuestionIndex: nextQuestionIndex,
          answers: updatedAnswers,
        ),
      );
      return true;
    } on Exception catch (e) {
      if (!isClosed) {
        _emitRecoverableError(e, current);
      }
      return false;
    } finally {
      _isSavingAnswer = false;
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
    final current = state;
    final abandoned = switch (current) {
      FamilyQuizSessionInProgress(:final role) => ('in_progress', role.name),
      FamilyQuizSessionLobby(:final role) => ('lobby', role.name),
      FamilyQuizSessionWaitingForOthers(:final role) => ('waiting', role.name),
      _ => null,
    };
    if (abandoned != null) {
      unawaited(
        _analyticsService.logFamilyQuizAbandoned(
          state: abandoned.$1,
          role: abandoned.$2,
        ),
      );
    }
    await _sessionSubscription?.cancel();
    _sessionSubscription = null;
    _activeDeviceId = null;
    _participantProgress = null;

    if (isClosed) return;
    emit(const FamilyQuizSessionIdle());
  }

  Future<void> closeJoining() async {
    await _updateJoining(reopen: false);
  }

  Future<void> reopenJoining() async {
    await _updateJoining(reopen: true);
  }

  Future<void> _updateJoining({required bool reopen}) async {
    final current = state;
    final session = switch (current) {
      FamilyQuizSessionLobby(:final session) => session,
      FamilyQuizSessionWaitingForOthers(:final session) => session,
      _ => null,
    };
    final role = switch (current) {
      FamilyQuizSessionLobby(:final role) => role,
      FamilyQuizSessionWaitingForOthers(:final role) => role,
      _ => null,
    };
    if (session == null ||
        role != FamilyQuizSessionRole.host ||
        _isUpdatingJoining ||
        (reopen ? !session.joiningClosed : session.joiningClosed)) {
      return;
    }

    _isUpdatingJoining = true;
    _emitJoiningUpdateState(current, isUpdating: true);

    try {
      if (reopen) {
        await _manageSession.reopenJoining(sessionId: session.id);
      } else {
        await _manageSession.closeJoining(sessionId: session.id);
      }
    } on Exception catch (e) {
      if (!isClosed) _emitRecoverableError(e, current);
    } finally {
      _isUpdatingJoining = false;
      if (!isClosed) _emitJoiningUpdateState(state, isUpdating: false);
    }
  }

  void _emitJoiningUpdateState(
    FamilyQuizSessionState current, {
    required bool isUpdating,
  }) {
    switch (current) {
      case FamilyQuizSessionLobby():
        emit(current.copyWith(isUpdatingJoining: isUpdating));
      case FamilyQuizSessionWaitingForOthers():
        emit(current.copyWith(isUpdatingJoining: isUpdating));
      default:
        return;
    }
  }

  Future<void> removeParticipant(String participantId) async {
    final current = state;
    final session = switch (current) {
      FamilyQuizSessionLobby(:final session) => session,
      FamilyQuizSessionWaitingForOthers(:final session) => session,
      _ => null,
    };
    final role = switch (current) {
      FamilyQuizSessionLobby(:final role) => role,
      FamilyQuizSessionWaitingForOthers(:final role) => role,
      _ => null,
    };
    if (session == null || role != FamilyQuizSessionRole.host) return;

    try {
      await _manageSession.removeParticipant(
        sessionId: session.id,
        participantId: participantId,
      );
    } on Exception catch (e) {
      if (!isClosed) _emitRecoverableError(e, current);
    }
  }

  Future<void> generateWithCompletedAnswers() async {
    final current = state;
    if (current is! FamilyQuizSessionWaitingForOthers ||
        current.role != FamilyQuizSessionRole.host) {
      return;
    }

    try {
      await _manageSession.generateWithCompletedAnswers(
        sessionId: current.session.id,
      );
    } on Exception catch (e) {
      if (!isClosed) _emitRecoverableError(e, current);
    }
  }

  void _emitRecoverableError(
    Exception error,
    FamilyQuizSessionState previousState,
  ) {
    if (isClosed) return;
    emit(FamilyQuizSessionError(message: error.toString()));
    if (!isClosed) emit(previousState);
  }

  Future<void> _subscribeToSession({
    required String sessionId,
    required String participantId,
    required String deviceId,
    required FamilyQuizSessionRole role,
    FamilyQuizParticipantProgress? participantProgress,
  }) async {
    await _sessionSubscription?.cancel();
    _activeDeviceId = deviceId;
    _participantProgress = participantProgress;

    if (isClosed) return;

    _sessionSubscription =
        _watchSession(sessionId: sessionId, deviceId: deviceId).listen(
          (session) {
            if (isClosed) return;

            try {
              _handleIncomingSession(
                session: session,
                participantId: participantId,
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

  void _handleIncomingSession({
    required FamilyQuizSession session,
    required String participantId,
    required FamilyQuizSessionRole role,
  }) {
    if (isClosed) return;

    FamilyQuizParticipant? participant;
    for (final candidate in session.participants) {
      if (candidate.id == participantId) {
        participant = candidate;
        break;
      }
    }

    if (participant == null) {
      final subscription = _sessionSubscription;
      _sessionSubscription = null;
      _activeDeviceId = null;
      _participantProgress = null;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
      emit(
        const FamilyQuizSessionError(
          message: 'You were removed from this family session by the host.',
        ),
      );
      return;
    }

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
      if (current is! FamilyQuizSessionWaitingForOthers) {
        unawaited(
          _analyticsService.logFamilyQuizWaitingViewed(
            role: role.name,
            participantCount: session.participants.length,
          ),
        );
      }
      emit(
        FamilyQuizSessionWaitingForOthers(
          session: session,
          participantId: participantId,
          role: role,
          isUpdatingJoining: _isUpdatingJoining,
        ),
      );
      return;
    }

    if (current is FamilyQuizSessionInProgress) {
      emit(current.copyWith(session: session));
      return;
    }

    if (participant.status == FamilyQuizParticipantStatus.started) {
      final progress = current is FamilyQuizSessionInProgress
          ? FamilyQuizParticipantProgress(
              currentQuestionIndex: current.currentQuestionIndex,
              answers: current.answers,
              isHost: current.role == FamilyQuizSessionRole.host,
            )
          : _participantProgress ??
                FamilyQuizParticipantProgress(
                  currentQuestionIndex: 0,
                  answers: const {},
                  isHost: role == FamilyQuizSessionRole.host,
                );
      final questionIds = familyQuizQuestionIdsForHost(
        isHost: role == FamilyQuizSessionRole.host,
      );
      final normalizedAnswers = Map<String, dynamic>.fromEntries(
        progress.answers.entries.where(
          (entry) => questionIds.contains(entry.key),
        ),
      );

      emit(
        FamilyQuizSessionInProgress(
          session: session,
          participantId: participantId,
          role: role,
          currentQuestionIndex: progress.currentQuestionIndex.clamp(
            0,
            questionIds.length - 1,
          ),
          answers: normalizedAnswers,
          questionIds: questionIds,
        ),
      );
      return;
    }

    emit(
      FamilyQuizSessionLobby(
        session: session,
        participantId: participantId,
        role: role,
        isUpdatingJoining: _isUpdatingJoining,
      ),
    );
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
    _activeDeviceId = null;
    _participantProgress = null;
    return super.close();
  }
}
