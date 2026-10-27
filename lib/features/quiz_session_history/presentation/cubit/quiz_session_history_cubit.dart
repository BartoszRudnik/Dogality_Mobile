import 'dart:async';

import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'quiz_session_history_state.dart';

class QuizSessionHistoryCubit extends Cubit<QuizSessionHistoryState> {
  QuizSessionHistoryCubit({required QuizSessionHistoryRepository repository})
    : _repository = repository,
      super(QuizSessionHistoryLoading()) {
    _watchHistory();
  }

  final QuizSessionHistoryRepository _repository;
  StreamSubscription<List<QuizSession>>? _subscription;
  bool _isRetrying = false;
  bool _isClosing = false;

  void _watchHistory() {
    _subscription = _repository.watchHistory().listen(
      (sessions) {
        if (sessions.isEmpty) {
          emit(QuizSessionHistoryEmpty());
        } else {
          emit(QuizSessionHistoryLoaded(quizSessions: sessions));
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
        emit(const QuizSessionHistoryError(message: 'Error loading history'));
      },
    );
  }

  Future<void> retry() async {
    if (_isRetrying || _isClosing) return;
    _isRetrying = true;
    try {
      await _subscription?.cancel();
      if (_isClosing || isClosed) return;
      emit(QuizSessionHistoryLoading());
      _watchHistory();
    } finally {
      _isRetrying = false;
    }
  }

  Future<bool> deleteSession(String sessionId) async {
    try {
      await _repository.deleteSession(sessionId);
      return true;
    } on Exception catch (e) {
      emit(QuizSessionHistoryError(message: 'Error deleting: $e'));
      return false;
    }
  }

  Future<bool> restoreSession(QuizSession session) async {
    try {
      await _repository.saveSession(session);
      return true;
    } on Exception catch (e) {
      emit(QuizSessionHistoryError(message: 'Error restoring quiz: $e'));
      return false;
    }
  }

  Future<void> clearAll() async {
    try {
      await _repository.clearAll();
    } on Exception catch (e) {
      emit(QuizSessionHistoryError(message: 'Error clearing history: $e'));
    }
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    await _subscription?.cancel();
    return super.close();
  }
}
