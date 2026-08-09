part of 'breed_report_cubit.dart';

abstract class BreedReportState {}

enum BreedReportSource {
  cache('cache'),
  generated('generated');

  const BreedReportSource(this.analyticsValue);

  final String analyticsValue;
}

class BreedReportInitial extends BreedReportState {}

class BreedReportLoading extends BreedReportState {}

class BreedReportLoaded extends BreedReportState {
  BreedReportLoaded(this.report, {required this.source});
  final BreedReport report;
  final BreedReportSource source;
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
