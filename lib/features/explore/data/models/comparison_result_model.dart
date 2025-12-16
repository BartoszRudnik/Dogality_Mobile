class ComparisonResultModel {
  ComparisonResultModel({
    required this.markdownContent,
    required this.source,
  });

  factory ComparisonResultModel.fromMap(Map<String, dynamic> map) {
    return ComparisonResultModel(
      markdownContent: map['markdown'] as String? ?? '',
      source: map['source'] as String? ?? 'unknown',
    );
  }

  final String markdownContent;
  final String source;
}
