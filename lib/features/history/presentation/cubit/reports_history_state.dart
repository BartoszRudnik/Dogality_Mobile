part of 'reports_history_cubit.dart';

sealed class ReportsHistoryState {}

class ReportsHistoryInitial extends ReportsHistoryState {}

class ReportsHistoryLoading extends ReportsHistoryState {}

class ReportsHistoryLoaded extends ReportsHistoryState {
  ReportsHistoryLoaded({
    required this.singleReports,
    required this.comparisons,
  });

  final List<UnlockedReportItem> singleReports;
  final List<UnlockedComparisonItem> comparisons;

  bool get isEmpty => singleReports.isEmpty && comparisons.isEmpty;
}

class MyReportsError extends ReportsHistoryState {}
