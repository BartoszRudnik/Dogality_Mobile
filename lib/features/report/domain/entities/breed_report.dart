class BreedReport {
  const BreedReport({
    required this.summary,
    required this.trainingTips,
    required this.healthRisks,
    required this.monthlyCostUsd,
    required this.bestFor,
    required this.funFact,
    required this.suggestedNames,
  });

  factory BreedReport.fromJson(Map<String, dynamic> json) {
    return BreedReport(
      summary: json['summary'] as String? ?? '',
      trainingTips:
          (json['training_tips'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      healthRisks:
          (json['health_risks'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      monthlyCostUsd: json['monthly_cost_estimate_usd'] as int? ?? 0,
      bestFor: json['best_for'] as String? ?? '',
      funFact: json['fun_fact'] as String? ?? '',
      suggestedNames:
          (json['suggested_names'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  final String summary;
  final List<String> trainingTips;
  final List<String> healthRisks;
  final int monthlyCostUsd;
  final String bestFor;
  final String funFact;
  final List<String> suggestedNames;
}
