import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/domain/services/matching_engine.dart';

class CalculateMatchUseCase {
  final BreedsRepository breedsRepository;
  final MatchingEngine matchingEngine;

  CalculateMatchUseCase({
    required this.breedsRepository,
    required this.matchingEngine,
  });

  Future<List<MatchResult>> call({
    required Map<String, Object> userAnswers,
  }) async {
    final allBreeds = await breedsRepository.getBreeds();

    if (allBreeds.isEmpty) {
      return [];
    }

    return matchingEngine.findMatches(allBreeds, userAnswers);
  }
}
