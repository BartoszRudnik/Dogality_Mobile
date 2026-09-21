import 'dart:convert';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/dog_training/data/models/training_plan_model.dart';
import 'package:flutter/services.dart';

abstract class TrainingLocalDataSource {
  String get contentLocale;

  Future<List<TrainingPlanModel>> getTrainingPlans();
}

class TrainingLocalDataSourceImpl implements TrainingLocalDataSource {
  TrainingLocalDataSourceImpl({
    required String Function() contentLanguageCode,
    AnalyticsService? analyticsService,
  }) : _contentLanguageCode = contentLanguageCode,
       _analyticsService = analyticsService;

  final String Function() _contentLanguageCode;
  final AnalyticsService? _analyticsService;

  static const _assetPath = 'assets/json/training_plans.json';
  static const _localizedAssetDirectory = 'assets/i18n/training';

  @override
  String get contentLocale => _contentLanguageCode();

  @override
  Future<List<TrainingPlanModel>> getTrainingPlans() async {
    final raw = await rootBundle.loadString(_assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final plans = decoded['plans'] as List? ?? [];
    final localizedPlans = await _loadLocalizedContent(contentLocale);

    return plans.map((plan) {
      final source = Map<String, dynamic>.from(plan as Map);
      final localized = localizedPlans[source['id']];
      return TrainingPlanModel.fromJson(
        _mergeLocalizedPlan(
          source,
          localized is Map ? Map<String, dynamic>.from(localized) : null,
        ),
      );
    }).toList();
  }

  Future<Map<String, dynamic>> _loadLocalizedContent(String locale) async {
    if (locale == 'en') {
      _analyticsService
          ?.logLocalizedContentLoaded(
            contentType: 'training_catalog',
            locale: locale,
            source: 'base_catalog',
          )
          .ignore();
      return const {};
    }

    try {
      final raw = await rootBundle.loadString(
        '$_localizedAssetDirectory/$locale.json',
      );
      final catalog = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      _analyticsService
          ?.logLocalizedContentLoaded(
            contentType: 'training_catalog',
            locale: locale,
            source: 'localized_asset',
          )
          .ignore();
      return catalog;
    } on Object {
      _analyticsService
          ?.logLocalizedContentMissing(
            contentType: 'training_catalog',
            locale: locale,
          )
          .ignore();
      return const {};
    }
  }

  Map<String, dynamic> _mergeLocalizedPlan(
    Map<String, dynamic> plan,
    Map<String, dynamic>? localized,
  ) {
    if (localized == null) return plan;

    final merged = Map<String, dynamic>.from(plan);
    _replaceString(merged, localized, 'title');
    _replaceString(merged, localized, 'description');

    final localizedSessions = localized['sessions'];
    if (localizedSessions is! Map) return merged;

    merged['sessions'] = (plan['sessions'] as List).map((session) {
      final source = Map<String, dynamic>.from(session as Map);
      final translated = localizedSessions[source['id']];
      if (translated is! Map) return source;

      final sessionMerged = Map<String, dynamic>.from(source);
      final content = Map<String, dynamic>.from(translated);
      _replaceString(sessionMerged, content, 'title');
      _replaceString(sessionMerged, content, 'tip');

      final steps = content['steps'];
      if (steps is List &&
          steps.length == (source['steps'] as List).length &&
          steps.every((step) => step is String && step.trim().isNotEmpty)) {
        sessionMerged['steps'] = List<String>.from(steps);
      }
      return sessionMerged;
    }).toList();
    return merged;
  }

  void _replaceString(
    Map<String, dynamic> target,
    Map<String, dynamic> localized,
    String key,
  ) {
    final value = localized[key];
    if (value is String && value.trim().isNotEmpty) target[key] = value;
  }
}
