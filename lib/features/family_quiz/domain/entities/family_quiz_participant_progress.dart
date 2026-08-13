import 'package:equatable/equatable.dart';

class FamilyQuizParticipantProgress extends Equatable {
  const FamilyQuizParticipantProgress({
    required this.currentQuestionIndex,
    required this.answers,
    required this.isHost,
  });

  final int currentQuestionIndex;
  final Map<String, dynamic> answers;
  final bool isHost;

  @override
  List<Object?> get props => [currentQuestionIndex, answers, isHost];
}
