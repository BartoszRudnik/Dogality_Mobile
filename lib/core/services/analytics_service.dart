import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Future<void> logQuizCompleted({required String resultBreed}) async {
    await _analytics.logEvent(
      name: 'quiz_completed',
      parameters: {'result_breed': resultBreed},
    );
  }

  Future<void> logBreedRemoved({required String breedName}) async {
    await _analytics.logEvent(
      name: 'breed_removed',
      parameters: {'breed_name': breedName},
    );
  }

  Future<void> logBreedSaved({required String breedName}) async {
    await _analytics.logEvent(
      name: 'breed_saved',
      parameters: {'breed_name': breedName},
    );
  }

  Future<void> logComparisonStarted({
    required String breedA,
    required String breedB,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_started',
      parameters: {'breed_a': breedA, 'breed_b': breedB},
    );
  }

  Future<void> logScreenView({required String screenName}) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  Future<void> logQuizStarted() async {
    await _analytics.logEvent(name: 'quiz_started');
  }

  Future<void> logQuestionAnswered({
    required String questionId,
    required String answer,
  }) async {
    await _analytics.logEvent(
      name: 'question_answered',
      parameters: {'question_id': questionId, 'answer': answer.toString()},
    );
  }
}
