import 'package:dogality/features/history/domain/entities/quiz_result.dart';

abstract class HistoryRepository {
  Future<int> saveResult(QuizResult result);
  Stream<List<QuizResult>> watchHistory();
  Future<void> deleteResult(int id);
  Future<void> clearAll();
}
