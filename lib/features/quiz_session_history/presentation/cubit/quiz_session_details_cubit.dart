import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'quiz_session_details_state.dart';

class QuizSessionDetailsCubit extends Cubit<QuizSessionDetailsState> {
  QuizSessionDetailsCubit({required QuizSessionHistoryRepository repository})
    : _repository = repository,
      super(QuizSessionDetailsLoading());

  final QuizSessionHistoryRepository _repository;

  Future<void> loadSession(String sessionId) async {
    emit(QuizSessionDetailsLoading());
    try {
      final session = await _repository.getSessionDetails(sessionId);
      if (session != null) {
        emit(QuizSessionDetailsLoaded(session));
      } else {
        emit(QuizSessionDetailsError('Nie znaleziono sesji o ID: $sessionId'));
      }
    } on Exception catch (e) {
      emit(QuizSessionDetailsError('Błąd pobierania sesji: $e'));
    }
  }
}
