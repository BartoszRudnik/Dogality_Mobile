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
      parameters: {'question_id': questionId, 'answer': answer},
    );
  }

  Future<void> logViewPaywall({String source = 'unknown'}) async {
    await _analytics.logEvent(
      name: 'view_paywall',
      parameters: {'source': source},
    );
  }

  Future<void> logPurchaseSuccess({
    required String productId,
    required double price,
    required String currency,
  }) async {
    await _analytics.logEvent(
      name: 'purchase_success',
      parameters: {
        'product_id': productId,
        'price': price,
        'currency': currency,
      },
    );
  }

  Future<void> logReportGenerated({
    required String breedId,
    required String breedName,
  }) async {
    await _analytics.logEvent(
      name: 'report_generated',
      parameters: {
        'breed_id': breedId,
        'breed_name': breedName,
      },
    );
  }

  Future<void> logComparisonReportGenerated({
    required String breedA,
    required String breedB,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_report_generated',
      parameters: {
        'breed_A': breedA,
        'breed_B': breedB,
      },
    );
  }

  Future<void> logClickGenerateReport({required String breedId}) async {
    await _analytics.logEvent(
      name: 'click_generate_report',
      parameters: {'breed_id': breedId},
    );
  }

  Future<void> logTrainingSessionStarted({
    required String sessionId,
    required String title,
    required int day,
  }) async {
    await _analytics.logEvent(
      name: 'training_session_started',
      parameters: {
        'session_id': sessionId,
        'title': title,
        'day': day,
      },
    );
  }

  Future<void> logTrainingSessionCompleted({
    required String sessionId,
    required String title,
    required int day,
  }) async {
    await _analytics.logEvent(
      name: 'training_session_completed',
      parameters: {
        'session_id': sessionId,
        'title': title,
        'day': day,
      },
    );
  }

  Future<void> logDogPhotoUploaded({
    required String dogId,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'dog_photo_uploaded',
      parameters: {
        'dog_id': dogId,
        'source': source,
      },
    );
  }
}
