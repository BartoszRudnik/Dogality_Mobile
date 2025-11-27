import 'package:dogality/features/quiz/domain/entities/breed.dart';

class MatchResult {
  final Breed breed;
  final double matchPercentage;
  final List<String> matchReasons;

  MatchResult({
    required this.breed,
    required this.matchPercentage,
    this.matchReasons = const [],
  });
}
