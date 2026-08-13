import 'dart:convert';

import 'package:crypto/crypto.dart';

class BreedReportPersonalization {
  const BreedReportPersonalization({
    required this.userAnswers,
    required this.matchPercentage,
    required this.matchReasons,
    required this.warnings,
    this.decisionContext = BreedReportDecisionContext.individual,
    this.participantCount,
    this.familySessionId,
  });

  static const int profileVersion = 1;

  final Map<String, Object> userAnswers;
  final int matchPercentage;
  final List<String> matchReasons;
  final List<String> warnings;
  final BreedReportDecisionContext decisionContext;
  final int? participantCount;
  final String? familySessionId;

  String cacheKeyForBreed(String breedId) {
    final digest = sha256
        .convert(utf8.encode(jsonEncode(toRequestPayload())))
        .toString()
        .substring(0, 24);

    return '${breedId}_profile_v${profileVersion}_$digest';
  }

  Map<String, dynamic> toRequestPayload() {
    final sortedAnswers = Map<String, Object>.fromEntries(
      userAnswers.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );

    return {
      'version': profileVersion,
      'answers': sortedAnswers,
      'matchPercentage': matchPercentage,
      'matchReasons': matchReasons,
      'warnings': warnings,
      if (decisionContext == BreedReportDecisionContext.family) ...{
        'decisionContext': decisionContext.name,
        if (participantCount != null) 'participantCount': participantCount,
        if (familySessionId != null) 'familySessionId': familySessionId,
      },
    };
  }
}

enum BreedReportDecisionContext { individual, family }
