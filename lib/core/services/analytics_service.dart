import 'package:dogality/core/services/storage_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  AnalyticsService({
    required StorageService storageService,
    required String Function() contentLanguageCode,
    FirebaseAnalytics? analytics,
  }) : _storageService = storageService,
       _contentLanguageCode = contentLanguageCode,
       _analytics = analytics ?? FirebaseAnalytics.instance;

  static const reportTypeBreed = 'breed';
  static const reportTypeComparison = 'comparison';
  static const reportTypeFamilyAddendum = 'family_addendum';
  static const reportTypePremium = 'premium';

  Future<void> logPremiumMascotOfferViewed({required String planId}) =>
      _logPremiumMascotOffer('premium_mascot_prompt_seen', planId);

  Future<void> logPremiumMascotOfferTapped({required String planId}) =>
      _logPremiumMascotOffer('premium_mascot_prompt_clicked', planId);

  Future<void> _logPremiumMascotOffer(String event, String planId) =>
      _analytics.logEvent(
        name: event,
        parameters: _funnelParameters(
          source: 'free_plan_completed',
          reportType: reportTypePremium,
          extra: {'screen': 'dog_details', 'plan_id': planId},
        ),
      );

  final FirebaseAnalytics _analytics;
  final StorageService _storageService;
  final String Function() _contentLanguageCode;
  final Set<String> _eventsInFlight = {};

  Map<String, Object> _funnelParameters({
    required String source,
    String? reportType,
    Map<String, Object> extra = const {},
  }) => {
    'source': source,
    'locale': _contentLanguageCode(),
    'report_type': ?reportType,
    ...extra,
  };

  Future<void> _logOnce({
    required String name,
    required String stableId,
    required Map<String, Object> parameters,
    String idParameter = 'transaction_id',
  }) async {
    if (stableId.isEmpty) {
      await _analytics.logEvent(name: name, parameters: parameters);
      return;
    }
    final eventKey = _storageService.analyticsEventKey(name, stableId);
    if (_eventsInFlight.contains(eventKey) ||
        _storageService.wasAnalyticsEventRecorded(name, stableId)) {
      return;
    }
    _eventsInFlight.add(eventKey);
    try {
      await _analytics.logEvent(
        name: name,
        parameters: {...parameters, idParameter: eventKey.split(':').last},
      );
      await _storageService.markAnalyticsEventRecorded(name, stableId);
    } finally {
      _eventsInFlight.remove(eventKey);
    }
  }

  Future<void> setAppLanguage(String languageCode) =>
      _analytics.setUserProperty(
        name: 'app_language',
        value: languageCode,
      );

  Future<void> logLanguageChanged({
    required String previousLocale,
    required String selectedLocale,
    required String resolvedLocale,
    required bool isSystemDefault,
  }) async {
    await setAppLanguage(resolvedLocale);
    await _analytics.logEvent(
      name: 'language_changed',
      parameters: {
        'previous_locale': previousLocale,
        'selected_locale': selectedLocale,
        'resolved_locale': resolvedLocale,
        'is_system_default': isSystemDefault ? 1 : 0,
      },
    );
  }

  Future<void> logLocalizedContentLoaded({
    required String contentType,
    required String locale,
    required String source,
  }) => _analytics.logEvent(
    name: 'localized_content_loaded',
    parameters: {
      'content_type': contentType,
      'locale': locale,
      'source': source,
    },
  );

  Future<void> logLocalizedContentMissing({
    required String contentType,
    required String locale,
  }) => _analytics.logEvent(
    name: 'localized_content_missing',
    parameters: {'content_type': contentType, 'locale': locale},
  );

  Future<void> logReportTranslationStarted({
    required String contentType,
    required String locale,
    String? sourceLocale,
  }) {
    final sourceLocaleParameters = switch (sourceLocale) {
      final value? => {'source_locale': value},
      null => const <String, String>{},
    };
    return _analytics.logEvent(
      name: 'report_translation_started',
      parameters: {
        'content_type': contentType,
        'locale': locale,
        ...sourceLocaleParameters,
      },
    );
  }

  Future<void> logReportTranslationCompleted({
    required String contentType,
    required String locale,
    required String source,
    required bool cacheHit,
  }) => _analytics.logEvent(
    name: 'report_translation_completed',
    parameters: {
      'content_type': contentType,
      'locale': locale,
      'source': source,
      'cache_hit': cacheHit ? 1 : 0,
    },
  );

  Future<void> logReportTranslationFailed({
    required String contentType,
    required String locale,
    required String errorCode,
  }) => _analytics.logEvent(
    name: 'report_translation_failed',
    parameters: {
      'content_type': contentType,
      'locale': locale,
      'error_code': errorCode,
    },
  );

  Future<void> logOnboardingStarted() async {
    await _analytics.logEvent(name: 'onboarding_started');
  }

  Future<void> logMascotImpression({
    required String screen,
    required String state,
    required String contextName,
  }) => _analytics.logEvent(
    name: 'mascot_impression',
    parameters: {
      'screen': screen,
      'state': state,
      'context': contextName,
      'locale': _contentLanguageCode(),
    },
  );

  Future<void> logMascotInteraction({
    required String screen,
    required String interactionType,
  }) => _analytics.logEvent(
    name: 'mascot_interaction',
    parameters: {'screen': screen, 'interaction_type': interactionType},
  );

  Future<void> logMascotJourney({
    required String event,
    required String source,
    int? answeredCount,
    int? totalQuestions,
  }) => _analytics.logEvent(
    name: event,
    parameters: {
      'source': source,
      'locale': _contentLanguageCode(),
      'answered_count': ?answeredCount,
      'total_questions': ?totalQuestions,
    },
  );

  Future<void> logOnboardingStepViewed({required String stepId}) async {
    await _analytics.logEvent(
      name: 'onboarding_step_viewed',
      parameters: {'step_id': stepId},
    );
  }

  Future<void> logOnboardingSkipped({required String stepId}) async {
    await _analytics.logEvent(
      name: 'onboarding_skipped',
      parameters: {'step_id': stepId},
    );
  }

  Future<void> logOnboardingCompleted({required String destination}) async {
    await _analytics.logEvent(
      name: 'onboarding_completed',
      parameters: {'destination': destination},
    );
  }

  Future<void> logHomeQuizCtaTapped({required String source}) async {
    await _analytics.logEvent(
      name: 'home_quiz_cta_tapped',
      parameters: {'source': source},
    );
  }

  Future<void> logQuizQuestionViewed({
    required String questionId,
    required int questionNumber,
  }) async {
    await _analytics.logEvent(
      name: 'quiz_question_viewed',
      parameters: {
        'question_id': questionId,
        'question_number': questionNumber,
      },
    );
  }

  Future<void> logQuizAbandoned({
    required int questionNumber,
    required int answersCount,
  }) async {
    await _analytics.logEvent(
      name: 'quiz_abandoned',
      parameters: {
        'question_number': questionNumber,
        'answers_count': answersCount,
      },
    );
  }

  Future<void> logResultsViewed({
    required String breedId,
    required int matchPercentage,
    String source = 'solo_quiz',
  }) async {
    await _analytics.logEvent(
      name: 'results_viewed',
      parameters: _funnelParameters(
        source: source,
        extra: {
          'breed_id': breedId,
          'match_percentage': matchPercentage,
        },
      ),
    );
  }

  Future<void> logQuizCompleted({required String breedId}) async {
    await _analytics.logEvent(
      name: 'quiz_completed',
      parameters: _funnelParameters(
        source: 'solo_quiz',
        extra: {'breed_id': breedId},
      ),
    );
  }

  Future<void> logQuizHistoryViewed() async {
    await _analytics.logEvent(name: 'quiz_history_viewed');
  }

  Future<void> logQuizHistorySessionOpened({
    required String topBreedId,
  }) async {
    await _analytics.logEvent(
      name: 'quiz_history_session_opened',
      parameters: {'top_breed_id': topBreedId},
    );
  }

  Future<void> logHistoryPlanTapped({
    required String breedId,
    required String action,
  }) async {
    await _analytics.logEvent(
      name: 'history_plan_tapped',
      parameters: {
        'breed_id': breedId,
        'action': action,
      },
    );
  }

  Future<void> logHistoryComparisonTapped({
    required String breedA,
    required String breedB,
  }) async {
    await _analytics.logEvent(
      name: 'history_comparison_tapped',
      parameters: {
        'breed_a': breedA,
        'breed_b': breedB,
      },
    );
  }

  Future<void> logHistoryFamilyQuizTapped() async {
    await _analytics.logEvent(name: 'history_family_quiz_tapped');
  }

  Future<void> logHistoryResultDeleted({
    required String topBreedId,
  }) async {
    await _analytics.logEvent(
      name: 'history_result_deleted',
      parameters: {'top_breed_id': topBreedId},
    );
  }

  Future<void> logHistoryResultRestored({
    required String topBreedId,
  }) async {
    await _analytics.logEvent(
      name: 'history_result_restored',
      parameters: {'top_breed_id': topBreedId},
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

  Future<void> logExploreViewed() async {
    await _analytics.logEvent(name: 'explore_viewed');
  }

  Future<void> logBreedSearchUsed({required int queryLength}) async {
    await _analytics.logEvent(
      name: 'breed_search_used',
      parameters: {'query_length': queryLength},
    );
  }

  Future<void> logBreedFilterApplied({
    required int filtersCount,
    required String sort,
  }) async {
    await _analytics.logEvent(
      name: 'breed_filter_applied',
      parameters: {'filters_count': filtersCount, 'sort': sort},
    );
  }

  Future<void> logExploreEmptyResults({
    required bool hasSearch,
    required int filtersCount,
  }) async {
    await _analytics.logEvent(
      name: 'explore_empty_results',
      parameters: {
        'has_search': hasSearch ? 1 : 0,
        'filters_count': filtersCount,
      },
    );
  }

  Future<void> logBreedDetailsViewed({
    required String breedId,
    required String source,
    required int matchPercentage,
  }) async {
    await _analytics.logEvent(
      name: 'breed_details_viewed',
      parameters: {
        'breed_id': breedId,
        'source': source,
        'match_percentage': matchPercentage,
      },
    );
  }

  Future<void> logBreedSavedFromExplore({
    required String breedId,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'breed_saved_from_explore',
      parameters: {'breed_id': breedId, 'source': source},
    );
  }

  Future<void> logComparisonModeStarted({required String source}) async {
    await _analytics.logEvent(
      name: 'comparison_mode_started',
      parameters: {'source': source},
    );
  }

  Future<void> logComparisonBreedSelected({
    required String breedId,
    required int selectedCount,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_breed_selected',
      parameters: {'breed_id': breedId, 'selected_count': selectedCount},
    );
  }

  Future<void> logAffiliateProductTapped({
    required String breedId,
    required String productType,
  }) async {
    await _analytics.logEvent(
      name: 'affiliate_product_tapped',
      parameters: {'breed_id': breedId, 'product_type': productType},
    );
  }

  Future<void> logPersonalizeReportTapped({
    required String breedId,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'personalize_report_tapped',
      parameters: {'breed_id': breedId, 'source': source},
    );
  }

  Future<void> logComparisonStarted({
    required String breedA,
    required String breedB,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_started',
      parameters: {
        'breed_a': breedA,
        'breed_b': breedB,
        'source': source,
      },
    );
  }

  Future<void> logScreenView({required String screenName}) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  Future<void> logQuizStarted() async {
    await _analytics.logEvent(
      name: 'quiz_started',
      parameters: _funnelParameters(source: 'solo_quiz'),
    );
  }

  Future<void> logQuestionAnswered({required String questionId}) async {
    await _analytics.logEvent(
      name: 'question_answered',
      parameters: _funnelParameters(
        source: 'solo_quiz',
        extra: {'question_id': questionId},
      ),
    );
  }

  Future<void> logPaywallViewed({
    required String source,
    String reportType = reportTypeBreed,
  }) async {
    await _analytics.logEvent(
      name: 'paywall_viewed',
      parameters: _funnelParameters(
        source: source,
        reportType: reportType,
      ),
    );
  }

  Future<void> logPackageSelected({
    required String source,
    required String packageId,
    String reportType = reportTypeBreed,
  }) async {
    await _analytics.logEvent(
      name: 'package_selected',
      parameters: _funnelParameters(
        source: source,
        reportType: reportType,
        extra: {'product_id': packageId},
      ),
    );
  }

  Future<void> logPurchaseStarted({
    required String source,
    required String packageId,
    String reportType = reportTypeBreed,
  }) async {
    await _analytics.logEvent(
      name: 'purchase_started',
      parameters: _funnelParameters(
        source: source,
        reportType: reportType,
        extra: {'product_id': packageId},
      ),
    );
  }

  Future<void> logPurchaseCompleted({
    required String productId,
    required double price,
    required String currency,
    required String source,
    required String transactionId,
    String reportType = reportTypeBreed,
  }) async {
    await _logOnce(
      name: 'purchase_completed',
      stableId: transactionId,
      parameters: _funnelParameters(
        source: source,
        reportType: reportType,
        extra: {
          'product_id': productId,
          'price': price,
          'currency': currency,
        },
      ),
    );
  }

  Future<void> logPurchaseFailed({
    required String packageId,
    required String errorCode,
    required String source,
    String reportType = reportTypeBreed,
  }) async {
    await _analytics.logEvent(
      name: 'purchase_failed',
      parameters: _funnelParameters(
        source: source,
        reportType: reportType,
        extra: {
          'product_id': packageId,
          'error_code': errorCode,
        },
      ),
    );
  }

  Future<void> logCreditGranted({
    required String packageId,
    required String source,
    String? transactionId,
    String reportType = reportTypeBreed,
  }) async {
    final parameters = _funnelParameters(
      source: source,
      reportType: reportType,
      extra: {'product_id': packageId},
    );
    if (transactionId == null) {
      await _analytics.logEvent(name: 'credit_granted', parameters: parameters);
      return;
    }
    await _logOnce(
      name: 'credit_granted',
      stableId: transactionId,
      parameters: parameters,
    );
  }

  Future<void> logReportCtaTapped({
    required String breedId,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'report_cta_tapped',
      parameters: {
        'breed_id': breedId,
        'source': source,
      },
    );
  }

  Future<void> logAccountRequiredShown({required String source}) async {
    await _analytics.logEvent(
      name: 'account_required_shown',
      parameters: {'source': source},
    );
  }

  Future<void> logAccountCompleted({required String source}) async {
    await _analytics.logEvent(
      name: 'account_completed',
      parameters: {'source': source},
    );
  }

  Future<void> logReportGenerationStarted({
    required String breedId,
    required int attempt,
  }) async {
    await _analytics.logEvent(
      name: 'report_generation_started',
      parameters: {
        'breed_id': breedId,
        'attempt': attempt,
      },
    );
  }

  Future<void> logReportGenerationCompleted({
    required String breedId,
    required int attempt,
  }) async {
    await _analytics.logEvent(
      name: 'report_generation_completed',
      parameters: {
        'breed_id': breedId,
        'attempt': attempt,
      },
    );
  }

  Future<void> logReportGenerationFailed({
    required String breedId,
    required int attempt,
    required String errorCode,
  }) async {
    await _analytics.logEvent(
      name: 'report_generation_failed',
      parameters: {
        'breed_id': breedId,
        'attempt': attempt,
        'error_code': errorCode,
      },
    );
  }

  Future<void> logReportViewed({
    required String breedId,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'report_viewed',
      parameters: _funnelParameters(
        source: source,
        reportType: reportTypeBreed,
        extra: {'breed_id': breedId},
      ),
    );
  }

  Future<void> logComparisonReportCtaTapped({
    required String breedA,
    required String breedB,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_report_cta_tapped',
      parameters: {
        'breed_a': breedA,
        'breed_b': breedB,
        'source': source,
      },
    );
  }

  Future<void> logComparisonReportGenerationStarted({
    required String breedA,
    required String breedB,
    required int attempt,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_report_generation_started',
      parameters: {
        'breed_a': breedA,
        'breed_b': breedB,
        'attempt': attempt,
        'source': source,
      },
    );
  }

  Future<void> logComparisonReportGenerationCompleted({
    required String breedA,
    required String breedB,
    required int attempt,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_report_generation_completed',
      parameters: {
        'breed_a': breedA,
        'breed_b': breedB,
        'attempt': attempt,
        'source': source,
      },
    );
  }

  Future<void> logComparisonReportCacheOpened({
    required String breedA,
    required String breedB,
    required String source,
    required String cacheSource,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_report_cache_opened',
      parameters: {
        'breed_a': breedA,
        'breed_b': breedB,
        'source': source,
        'cache_source': cacheSource,
      },
    );
  }

  Future<void> logComparisonReportGenerationFailed({
    required String breedA,
    required String breedB,
    required int attempt,
    required String errorCode,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_report_generation_failed',
      parameters: {
        'breed_a': breedA,
        'breed_b': breedB,
        'attempt': attempt,
        'error_code': errorCode,
        'source': source,
      },
    );
  }

  Future<void> logComparisonReportViewed({
    required String breedA,
    required String breedB,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'comparison_report_viewed',
      parameters: _funnelParameters(
        source: source,
        reportType: reportTypeComparison,
        extra: {
          'breed_a': breedA,
          'breed_b': breedB,
        },
      ),
    );
  }

  Future<void> logReportPreviewViewed({
    required String breedId,
    required int matchPercentage,
    String source = 'quiz_results',
  }) async {
    await _analytics.logEvent(
      name: 'report_preview_viewed',
      parameters: _funnelParameters(
        source: source,
        reportType: reportTypeBreed,
        extra: {
          'breed_id': breedId,
          'match_percentage': matchPercentage,
        },
      ),
    );
  }

  Future<void> logReportSampleViewed({
    required String breedId,
    required int matchPercentage,
  }) async {
    await _analytics.logEvent(
      name: 'report_sample_viewed',
      parameters: _funnelParameters(
        source: 'quiz_results_preview',
        reportType: reportTypeBreed,
        extra: {
          'breed_id': breedId,
          'match_percentage': matchPercentage,
          'sample_version': 2,
        },
      ),
    );
  }

  Future<void> logReportSampleCtaTapped({required String breedId}) async {
    await _analytics.logEvent(
      name: 'report_sample_cta_tapped',
      parameters: _funnelParameters(
        source: 'quiz_results_preview',
        reportType: reportTypeBreed,
        extra: {'breed_id': breedId, 'sample_version': 2},
      ),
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

  Future<void> logDogAdded({required String dogId}) => _logOnce(
    name: 'dog_added',
    stableId: dogId,
    idParameter: 'event_id',
    parameters: _funnelParameters(source: 'my_dogs'),
  );

  Future<void> logFirstFreeSessionCompleted({
    required String dogId,
    required String planId,
    required String sessionId,
  }) => _logOnce(
    name: 'first_free_session_completed',
    stableId: dogId,
    idParameter: 'event_id',
    parameters: _funnelParameters(
      source: 'my_dogs',
      extra: {'plan_id': planId, 'session_id': sessionId},
    ),
  );

  Future<void> logPremiumSessionCompleted({
    required String dogId,
    required String planId,
    required String sessionId,
  }) => _logOnce(
    name: 'premium_session_completed',
    stableId: '$dogId:$sessionId',
    idParameter: 'event_id',
    parameters: _funnelParameters(
      source: 'my_dogs',
      reportType: reportTypePremium,
      extra: {'plan_id': planId, 'session_id': sessionId},
    ),
  );

  Future<void> logPremiumPaywallViewed({required String source}) =>
      _analytics.logEvent(
        name: 'premium_paywall_viewed',
        parameters: _funnelParameters(
          source: source,
          reportType: reportTypePremium,
        ),
      );

  Future<void> logPremiumPurchaseCompleted({
    required String source,
    required String productId,
    required String transactionId,
    required double price,
    required String currency,
  }) => _logOnce(
    name: 'premium_purchase_completed',
    stableId: transactionId,
    parameters: _funnelParameters(
      source: source,
      reportType: reportTypePremium,
      extra: {
        'product_id': productId,
        'price': price,
        'currency': currency,
      },
    ),
  );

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

  Future<void> logMyDogsPaywallViewed({
    required String source,
    String? dogId,
    String? planId,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_paywall_viewed',
      parameters: _funnelParameters(
        source: source,
        reportType: reportTypePremium,
        extra: {
          'dog_id': ?dogId,
          'plan_id': ?planId,
        },
      ),
    );
  }

  Future<void> logMyDogsLockedPlanTapped({
    required String dogId,
    required String planId,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_locked_plan_tapped',
      parameters: {
        'dog_id': dogId,
        'plan_id': planId,
      },
    );
  }

  Future<void> logMyDogsSecondDogLocked() async {
    await _analytics.logEvent(
      name: 'my_dogs_second_dog_locked',
    );
  }

  Future<void> logMyDogsPlanSelected({
    required String source,
    required String packageId,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_plan_selected',
      parameters: _funnelParameters(
        source: source,
        reportType: reportTypePremium,
        extra: {'product_id': packageId},
      ),
    );
  }

  Future<void> logMyDogsPurchaseStarted({
    required String source,
    required String packageId,
    required bool isAuthenticated,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_purchase_started',
      parameters: _funnelParameters(
        source: source,
        reportType: reportTypePremium,
        extra: {
          'product_id': packageId,
          'is_authenticated': isAuthenticated ? 1 : 0,
        },
      ),
    );
  }

  Future<void> logMyDogsPurchaseFailed({
    required String source,
    required String packageId,
    required String errorCode,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_purchase_failed',
      parameters: _funnelParameters(
        source: source,
        reportType: reportTypePremium,
        extra: {'product_id': packageId, 'error_code': errorCode},
      ),
    );
  }

  Future<void> logMyDogsPurchaseCancelled({
    required String source,
    required String packageId,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_purchase_cancelled',
      parameters: {
        'source': source,
        'package_id': packageId,
      },
    );
  }

  Future<void> logMyDogsRestoreTapped({
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_restore_tapped',
      parameters: {
        'source': source,
      },
    );
  }

  Future<void> logMyDogsRestoreSuccess({
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_restore_success',
      parameters: {
        'source': source,
      },
    );
  }

  Future<void> logMyDogsRestoreNoAccess({
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_restore_no_access',
      parameters: {
        'source': source,
      },
    );
  }

  Future<void> logMyDogsAuthRequiredShown({
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'my_dogs_auth_required_shown',
      parameters: {
        'source': source,
      },
    );
  }

  Future<void> logFamilyQuizSessionCreated() async {
    await _analytics.logEvent(name: 'family_quiz_session_created');
  }

  Future<void> logFamilyQuizViewed() async {
    await _analytics.logEvent(name: 'family_quiz_viewed');
  }

  Future<void> logFamilyQuizCreateFailed({required String errorType}) async {
    await _analytics.logEvent(
      name: 'family_quiz_create_failed',
      parameters: {'error_type': errorType},
    );
  }

  Future<void> logFamilyQuizResumed({required String role}) async {
    await _analytics.logEvent(
      name: 'family_quiz_resumed',
      parameters: {'role': role},
    );
  }

  Future<void> logFamilyQuizQuestionAnswered({
    required String role,
    required int questionNumber,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_question_answered',
      parameters: {'role': role, 'question_number': questionNumber},
    );
  }

  Future<void> logFamilyQuizAbandoned({
    required String state,
    required String role,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_abandoned',
      parameters: {'state': state, 'role': role},
    );
  }

  Future<void> logFamilyQuizWaitingViewed({
    required String role,
    required int participantCount,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_waiting_viewed',
      parameters: {'role': role, 'participant_count': participantCount},
    );
  }

  Future<void> logFamilyQuizResultsViewed({
    required int participantCount,
    required int matchCount,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_results_viewed',
      parameters: {
        'participant_count': participantCount,
        'match_count': matchCount,
      },
    );
  }

  Future<void> logFamilyMatchOpened({
    required String breedId,
    required int rank,
  }) async {
    await _analytics.logEvent(
      name: 'family_match_opened',
      parameters: {'breed_id': breedId, 'rank': rank},
    );
  }

  Future<void> logFamilyConflictViewed({required int conflictCount}) async {
    await _analytics.logEvent(
      name: 'family_conflict_viewed',
      parameters: {'conflict_count': conflictCount},
    );
  }

  Future<void> logFamilyPlanTapped({
    required String breedId,
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'family_plan_tapped',
      parameters: {'breed_id': breedId, 'source': source},
    );
  }

  Future<void> logFamilyPlanUnlocked({
    required String breedId,
    required int participantCount,
  }) async {
    await _analytics.logEvent(
      name: 'family_plan_unlocked',
      parameters: _funnelParameters(
        source: 'family_quiz',
        reportType: reportTypeFamilyAddendum,
        extra: {
          'breed_id': breedId,
          'participant_count': participantCount,
        },
      ),
    );
  }

  Future<void> logFamilyQuizPromotionTapped({required String source}) async {
    await _analytics.logEvent(
      name: 'family_quiz_promotion_tapped',
      parameters: {'source': source},
    );
  }

  Future<void> logFamilyDecisionPlanPreviewViewed({
    required String breedId,
    required int participantCount,
  }) async {
    await _analytics.logEvent(
      name: 'family_decision_plan_preview_viewed',
      parameters: {
        'breed_id': breedId,
        'participant_count': participantCount,
      },
    );
  }

  Future<void> logFamilyQuizInviteShared() async {
    await _analytics.logEvent(name: 'family_quiz_invite_shared');
  }

  Future<void> logFamilyQuizInviteOpened({
    required bool isAuthenticated,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_invite_opened',
      parameters: {
        'is_authenticated': isAuthenticated.toString(),
      },
    );
  }

  Future<void> logFamilyQuizJoinStarted() async {
    await _analytics.logEvent(name: 'family_quiz_join_started');
  }

  Future<void> logFamilyQuizJoinSucceeded() async {
    await _analytics.logEvent(name: 'family_quiz_join_succeeded');
  }

  Future<void> logFamilyQuizJoinFailed({
    required String errorType,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_join_failed',
      parameters: {
        'error_type': errorType,
      },
    );
  }

  Future<void> logFamilyQuizStarted({
    required String role,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_started',
      parameters: {'role': role},
    );
  }

  Future<void> logFamilyQuizCompleted({
    required String role,
    required int participantCount,
  }) async {
    await _analytics.logEvent(
      name: 'family_quiz_completed',
      parameters: {
        'role': role,
        'participant_count': participantCount,
      },
    );
  }
}
