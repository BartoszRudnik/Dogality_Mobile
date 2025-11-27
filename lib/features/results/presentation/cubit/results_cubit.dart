import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'results_state.dart';

class ResultsCubit extends Cubit<ResultsState> {
  final CalculateMatchUseCase calculateMatchUseCase;

  ResultsCubit({required this.calculateMatchUseCase})
    : super(ResultsInitial());

  Future<void> calculateResults(Map<String, Object> userAnswers) async {
    emit(ResultsLoading());

    try {
      final results = await calculateMatchUseCase(userAnswers: userAnswers);

      if (results.isEmpty) {
        emit(
          ResultsError(
            "We couldn't find a perfect match based on your strict criteria. Try relaxing some filters.",
          ),
        );
      } else {
        emit(ResultsLoaded(results));
      }
    } catch (e) {
      emit(ResultsError("Something went wrong: ${e.toString()}"));
    }
  }
}
