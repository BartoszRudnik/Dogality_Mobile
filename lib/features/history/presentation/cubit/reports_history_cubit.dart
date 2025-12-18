import 'package:dogality/features/history/domain/entities/unlocked_comparison_item.dart';
import 'package:dogality/features/history/domain/entities/unlocked_report_item.dart';
import 'package:dogality/features/history/domain/repositories/reports_history_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'reports_history_state.dart';

class ReportsHistoryCubit extends Cubit<ReportsHistoryState> {
  ReportsHistoryCubit({required ReportsHistoryRepository repository})
    : _repository = repository,
      super(ReportsHistoryInitial());

  final ReportsHistoryRepository _repository;

  Future<void> loadReports() async {
    try {
      emit(ReportsHistoryLoading());

      final results = await Future.wait([
        _repository.getUnlockedBreedReports(),
        _repository.getUnlockedComparisons(),
      ]);

      emit(
        ReportsHistoryLoaded(
          singleReports: results[0] as List<UnlockedReportItem>,
          comparisons: results[1] as List<UnlockedComparisonItem>,
        ),
      );
    } on Exception catch (_) {
      emit(MyReportsError());
    }
  }
}
