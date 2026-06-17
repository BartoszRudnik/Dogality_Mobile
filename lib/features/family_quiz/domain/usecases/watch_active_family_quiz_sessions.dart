import 'package:dogality/features/family_quiz/domain/entities/family_quiz_session_lookup.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class WatchActiveFamilyQuizSessions {
  WatchActiveFamilyQuizSessions({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Stream<List<FamilyQuizSessionLookup>> call({
    required String userId,
  }) {
    return repository.watchActiveSessions(userId: userId);
  }
}
