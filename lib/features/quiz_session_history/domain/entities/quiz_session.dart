import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';

class QuizSession {
  const QuizSession({
    required this.id,
    required this.completedAt,
    required this.matches,
  });

  final String id;
  final DateTime completedAt;
  final List<QuizMatch> matches;
}
