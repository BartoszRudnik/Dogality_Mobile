class QuizMatch {
  const QuizMatch({
    required this.breedId,
    required this.breedName,
    required this.percentage,
    required this.rank,
    required this.imageUrl,
  });

  final String breedId;
  final String breedName;
  final String imageUrl;
  final double percentage;
  final int rank;
}
