part of 'report_cubit.dart';

abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportLoaded extends ReportState {
  ReportLoaded(this.report);
  final BreedReport report;
}

class ReportError extends ReportState {
  ReportError(this.message);
  final String message;
}
