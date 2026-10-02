import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockFirebaseAnalytics extends Mock implements FirebaseAnalytics {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockFirebaseAnalytics analytics;
  late StorageService storage;
  late AnalyticsService service;
  var locale = 'en';

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    analytics = _MockFirebaseAnalytics();
    when(
      () => analytics.logEvent(
        name: any(named: 'name'),
        parameters: any(named: 'parameters'),
      ),
    ).thenAnswer((_) async {});
    storage = StorageService();
    await storage.init();
    locale = 'en';
    service = AnalyticsService(
      storageService: storage,
      contentLanguageCode: () => locale,
      analytics: analytics,
    );
  });

  Map<String, Object> parametersFor(String name) {
    final captured = verify(
      () => analytics.logEvent(
        name: name,
        parameters: captureAny(named: 'parameters'),
      ),
    ).captured;
    return captured.single as Map<String, Object>;
  }

  test(
    'mascot events contain bounded product states, not profile answers',
    () async {
      await service.logMascotImpression(
        screen: 'results',
        state: 'matchFound',
        contextName: 'match_reveal',
      );
      await service.logMascotInteraction(
        screen: 'results',
        interactionType: 'tap',
      );
      await service.logMascotJourney(
        event: 'profile_completion_changed',
        source: 'solo_quiz',
        answeredCount: 4,
        totalQuestions: 13,
      );
      expect(parametersFor('mascot_impression'), {
        'screen': 'results',
        'state': 'matchFound',
        'context': 'match_reveal',
        'locale': 'en',
      });
      expect(parametersFor('mascot_interaction'), {
        'screen': 'results',
        'interaction_type': 'tap',
      });
      expect(parametersFor('profile_completion_changed'), {
        'source': 'solo_quiz',
        'locale': 'en',
        'answered_count': 4,
        'total_questions': 13,
      });
    },
  );

  test(
    'Premium mascot exposure and tap share the same offer dimensions',
    () async {
      await service.logPremiumMascotOfferViewed(planId: 'recall');
      await service.logPremiumMascotOfferTapped(planId: 'recall');
      final seen = parametersFor('premium_mascot_prompt_seen');
      expect(seen, parametersFor('premium_mascot_prompt_clicked'));
      expect(seen, {
        'source': 'free_plan_completed',
        'screen': 'dog_details',
        'locale': 'en',
        'report_type': 'premium',
        'plan_id': 'recall',
      });
    },
  );

  test(
    'report funnel uses stable dimensions and never logs a quiz answer',
    () async {
      await service.logQuizStarted();
      await service.logQuestionAnswered(questionId: 'home_type');
      await service.logQuizCompleted(breedId: 'norwich_terrier');
      locale = 'pl';
      await service.logPaywallViewed(
        source: 'quiz_results',
      );

      expect(parametersFor('quiz_started'), {
        'source': 'solo_quiz',
        'locale': 'en',
      });
      expect(parametersFor('question_answered'), {
        'source': 'solo_quiz',
        'locale': 'en',
        'question_id': 'home_type',
      });
      expect(parametersFor('quiz_completed')['breed_id'], 'norwich_terrier');
      expect(parametersFor('paywall_viewed'), {
        'source': 'quiz_results',
        'locale': 'pl',
        'report_type': 'breed',
      });
    },
  );

  test(
    'free sample joins the existing localized breed-report funnel',
    () async {
      locale = 'pl';
      await service.logReportSampleViewed(
        breedId: 'norwich_terrier',
        matchPercentage: 92,
      );
      await service.logReportSampleCtaTapped(breedId: 'norwich_terrier');

      expect(parametersFor('report_sample_viewed'), {
        'source': 'quiz_results_preview',
        'locale': 'pl',
        'report_type': 'breed',
        'breed_id': 'norwich_terrier',
        'match_percentage': 92,
        'sample_version': 2,
      });
      expect(parametersFor('report_sample_cta_tapped'), {
        'source': 'quiz_results_preview',
        'locale': 'pl',
        'report_type': 'breed',
        'breed_id': 'norwich_terrier',
        'sample_version': 2,
      });
    },
  );

  test(
    'store purchase and confirmed credit are distinct and deduplicated',
    () async {
      Future<void> recordPurchase() => service.logPurchaseCompleted(
        productId: 'com.rudnik.dogality.starter',
        price: 0.99,
        currency: 'USD',
        source: 'quiz_results',
        transactionId: 'store-transaction-1',
      );

      await recordPurchase();
      await recordPurchase();
      expect(parametersFor('purchase_completed'), containsPair('price', 0.99));
      verifyNever(
        () => analytics.logEvent(
          name: 'credit_granted',
          parameters: any(named: 'parameters'),
        ),
      );

      service = AnalyticsService(
        storageService: storage,
        contentLanguageCode: () => locale,
        analytics: analytics,
      );
      await recordPurchase();
      await service.logCreditGranted(
        packageId: 'com.rudnik.dogality.starter',
        source: 'quiz_results',
        transactionId: 'store-transaction-1',
      );
      await service.logCreditGranted(
        packageId: 'com.rudnik.dogality.starter',
        source: 'quiz_results',
        transactionId: 'store-transaction-1',
      );
      expect(parametersFor('credit_granted')['report_type'], 'breed');
    },
  );

  test('Premium purchase counts once per store transaction', () async {
    await service.logPremiumPaywallViewed(source: 'my_dogs');
    await service.logPremiumPurchaseCompleted(
      source: 'my_dogs',
      productId: 'com.rudnik.dogality.subscription.premium.monthly',
      transactionId: 'subscription-1',
      price: 4.99,
      currency: 'USD',
    );
    await service.logPremiumPurchaseCompleted(
      source: 'my_dogs',
      productId: 'com.rudnik.dogality.subscription.premium.monthly',
      transactionId: 'subscription-1',
      price: 4.99,
      currency: 'USD',
    );

    expect(parametersFor('premium_paywall_viewed')['locale'], 'en');
    expect(
      parametersFor('premium_purchase_completed')['report_type'],
      'premium',
    );
  });

  test('first free success and each paid session count only once', () async {
    await service.logDogAdded(dogId: 'dog-1');
    await service.logDogAdded(dogId: 'dog-1');
    await service.logFirstFreeSessionCompleted(
      dogId: 'dog-1',
      planId: 'starter',
      sessionId: 'free-1',
    );
    await service.logFirstFreeSessionCompleted(
      dogId: 'dog-1',
      planId: 'starter',
      sessionId: 'free-2',
    );
    await service.logPremiumSessionCompleted(
      dogId: 'dog-1',
      planId: 'advanced',
      sessionId: 'paid-1',
    );
    await service.logPremiumSessionCompleted(
      dogId: 'dog-1',
      planId: 'advanced',
      sessionId: 'paid-1',
    );

    expect(parametersFor('dog_added')['source'], 'my_dogs');
    expect(
      parametersFor('first_free_session_completed')['session_id'],
      'free-1',
    );
    expect(
      parametersFor('premium_session_completed')['report_type'],
      'premium',
    );
  });
}
