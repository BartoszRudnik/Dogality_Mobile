import 'package:dogality/features/quiz/domain/entities/breed.dart';

class QuizMatch {
  const QuizMatch({
    required this.breed,
    required this.percentage,
    required this.rank,
    this.matchReasons = const [],
    this.warnings = const [],
  });

  final Breed breed;
  final int percentage;
  final int rank;
  final List<String> matchReasons;
  final List<String> warnings;
}
