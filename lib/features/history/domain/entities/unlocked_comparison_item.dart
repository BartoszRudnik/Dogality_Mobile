class UnlockedComparisonItem {
  const UnlockedComparisonItem({
    required this.id,
    required this.breed1,
    required this.breed2,
    required this.unlockedAt,
    this.breed1Id,
    this.breed2Id,
  });

  final String id;
  final String breed1;
  final String breed2;
  final String? breed1Id;
  final String? breed2Id;
  final DateTime unlockedAt;
}
