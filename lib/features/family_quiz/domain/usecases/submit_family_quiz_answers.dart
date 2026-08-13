import 'package:dogality/features/family_quiz/domain/repositories/family_quiz_repository.dart';

class SubmitFamilyQuizAnswers {
  SubmitFamilyQuizAnswers({
    required this.repository,
  });

  final FamilyQuizRepository repository;

  Future<void> call({
    required String sessionId,
    required String participantId,
    required String deviceId,
    required Map<String, dynamic> answers,
    required int currentQuestionIndex,
    required int questionCount,
  }) {
    return repository.submitAnswers(
      sessionId: sessionId,
      participantId: participantId,
      deviceId: deviceId,
      answers: answers,
      currentQuestionIndex: currentQuestionIndex,
      questionCount: questionCount,
    );
  }
}
