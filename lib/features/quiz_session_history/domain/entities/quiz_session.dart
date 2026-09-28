import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';

class QuizSession {
  const QuizSession({
    required this.id,
    required this.completedAt,
    required this.matches,
    this.userAnswers = const {},
    this.scoringVersion = 1,
  });

  final String id;
  final DateTime completedAt;
  final List<QuizMatch> matches;
  final Map<String, Object> userAnswers;
  final int scoringVersion;

  bool get hasPersonalization => userAnswers.isNotEmpty;
}
