import 'package:dogality/features/quiz/domain/entities/breed.dart';

class MatchResult {
  final Breed breed;
  final int matchPercentage;
  final List<String> matchReasons;
  final List<String> warnings;

  MatchResult({
    required this.breed,
    required this.matchPercentage,
    this.matchReasons = const [],
    this.warnings = const [],
  });
}
