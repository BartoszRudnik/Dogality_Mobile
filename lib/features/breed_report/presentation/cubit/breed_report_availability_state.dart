part of 'breed_report_availability_cubit.dart';

abstract class BreedReportAvailabilityState {}

class BreedReportAvailabilityInitial extends BreedReportAvailabilityState {}

class BreedReportAvailabilityLoading extends BreedReportAvailabilityState {}

class BreedReportAvailable extends BreedReportAvailabilityState {
  BreedReportAvailable({required this.report});
  final BreedReport report;
}

class BreedReportMissing extends BreedReportAvailabilityState {}
