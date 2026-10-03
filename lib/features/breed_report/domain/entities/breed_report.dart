class BreedReport {
  const BreedReport({
    required this.markdownContent,
    this.contentVersion = 1,
  });

  factory BreedReport.fromJson(Map<String, dynamic> json) {
    return BreedReport(
      markdownContent: json['markdown'] as String? ?? '',
      contentVersion: switch (json['contentVersion']) {
        2 => 2,
        3 => 3,
        _ => 1,
      },
    );
  }

  final String markdownContent;
  final int contentVersion;
}
