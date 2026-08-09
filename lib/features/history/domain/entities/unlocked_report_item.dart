class UnlockedReportItem {
  const UnlockedReportItem({
    required this.id,
    required this.breedId,
    required this.breedName,
    required this.unlockedAt,
    this.markdownContent,
  });

  final String id;
  final String breedId;
  final String breedName;
  final DateTime unlockedAt;
  final String? markdownContent;
}
