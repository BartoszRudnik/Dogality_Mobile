import 'package:dogality/features/family_quiz/domain/entities/family_quiz_result.dart';
import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class GetFamilyQuizResults {
  GetFamilyQuizResults({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Future<FamilyQuizResult> call({
    required String sessionId,
  }) {
    return repository.getResults(
      sessionId: sessionId,
    );
  }
}
