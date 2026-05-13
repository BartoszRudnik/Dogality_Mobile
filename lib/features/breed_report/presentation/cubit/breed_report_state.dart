part of 'breed_report_cubit.dart';

abstract class BreedReportState {}

class BreedReportInitial extends BreedReportState {}

class BreedReportLoading extends BreedReportState {}

class BreedReportLoaded extends BreedReportState {
  BreedReportLoaded(this.report);
  final BreedReport report;
}

class BreedReportError extends BreedReportState {
  BreedReportError(this.message);
  final String message;
}

class BreedReportAccountRequired extends BreedReportState {
  BreedReportAccountRequired();
}

class BreedReportPremiumRequired extends BreedReportState {
  BreedReportPremiumRequired();
}

class BreedReportAvailable extends BreedReportState {
  BreedReportAvailable(this.report);
  final BreedReport report;
}

class BreedReportMissing extends BreedReportState {}
