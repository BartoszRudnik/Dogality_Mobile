class BreedReport {
  const BreedReport({
    required this.markdownContent,
  });

  factory BreedReport.fromJson(Map<String, dynamic> json) {
    return BreedReport(
      markdownContent: json['markdown'] as String? ?? '',
    );
  }

  final String markdownContent;
}
