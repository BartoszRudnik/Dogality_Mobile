import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/explore/data/models/comparison_result_model.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'comparison_state.dart';

class ComparisonCubit extends Cubit<ComparisonState> {
  ComparisonCubit({required ComparisonRepository repository})
    : _repository = repository,
      super(ComparisonInitial());

  final ComparisonRepository _repository;

  Future<void> generateComparison(String breed1, String breed2) async {
    emit(ComparisonLoading());

    final result = await _repository.getComparison(breed1, breed2);

    switch (result) {
      case Success(value: final report):
        emit(ComparisonSuccess(report: report));
      case Failure(error: final failure):
        if (failure is QuotaFailure) {
          emit(const ComparisonPremiumRequired());
        } else {
          emit(ComparisonFailure(message: failure.message));
        }
    }
  }

  Future<void> checkAvailability(String breed1, String breed2) async {
    try {
      final report = await _repository.getUnlockedReport(breed1, breed2);

      if (report != null) {
        emit(ComparisonAvailable(report: report));
      }
    } on Exception catch (_) {}
  }

  void showUnlockedReport() {
    if (state is ComparisonAvailable) {
      final report = (state as ComparisonAvailable).report;
      emit(ComparisonSuccess(report: report));
    }
  }
}
