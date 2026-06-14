import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class WatchPastFamilyQuizSessions {
  WatchPastFamilyQuizSessions({
    required FamilyQuizRepository repository,
  }) : _repository = repository;

  final FamilyQuizRepository _repository;

  Stream<List<FamilyQuizSessionLookup>> call({
    required String userId,
  }) {
    return _repository.watchPastSessions(userId: userId);
  }
}
