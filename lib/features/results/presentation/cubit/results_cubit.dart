import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'results_state.dart';

class ResultsCubit extends Cubit<ResultsState> {
  final BreedsRepository breedsRepository;
  final CalculateMatchUseCase calculateMatchUseCase;

  ResultsCubit({
    required this.breedsRepository,
    required this.calculateMatchUseCase,
  }) : super(ResultsInitial());

  Future<void> calculateResults(Map<String, Object> userAnswers) async {
    emit(ResultsLoading());

    try {
      final allBreeds = await breedsRepository.getBreeds();

      if (allBreeds.isEmpty) {
        emit(ResultsError("Failed to load breeds data."));
        return;
      }

      final results = calculateMatchUseCase(
        allBreeds: allBreeds,
        userAnswers: userAnswers,
      );

      if (results.isEmpty) {
        emit(ResultsError("No matches found. Try adjusting your filters."));
      } else {
        emit(ResultsLoaded(results));
      }
    } catch (e) {
      emit(ResultsError("Unexpected error: $e"));
    }
  }
}
