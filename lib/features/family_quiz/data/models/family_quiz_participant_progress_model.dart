import 'package:dogality/features/family_quiz/domain/entities/family_quiz_participant_progress.dart';

class FamilyQuizParticipantProgressModel extends FamilyQuizParticipantProgress {
  const FamilyQuizParticipantProgressModel({
    required super.currentQuestionIndex,
    required super.answers,
    required super.isHost,
  });

  factory FamilyQuizParticipantProgressModel.fromMap(
    Map<String, dynamic> data,
  ) {
    final rawAnswers = data['answers'];
    final currentIndex = (data['currentQuestionIndex'] as num?)?.toInt() ?? 0;

    return FamilyQuizParticipantProgressModel(
      currentQuestionIndex: currentIndex.clamp(0, 13),
      answers: rawAnswers is Map
          ? Map<String, dynamic>.from(rawAnswers)
          : const <String, dynamic>{},
      isHost: data['role'] == 'host',
    );
  }
}
