part of 'report_availability_cubit.dart';

abstract class ReportAvailabilityState {}

class ReportAvailabilityInitial extends ReportAvailabilityState {}

class ReportAvailabilityLoading extends ReportAvailabilityState {}

class ReportAvailable extends ReportAvailabilityState {
  ReportAvailable({required this.report});
  final BreedReport report;
}

class ReportMissing extends ReportAvailabilityState {}
