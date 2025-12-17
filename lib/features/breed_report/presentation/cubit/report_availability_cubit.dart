import 'package:dogality/core/services/report_service.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'report_availability_state.dart';

class ReportAvailabilityCubit extends Cubit<ReportAvailabilityState> {
  ReportAvailabilityCubit({required this.reportService})
    : super(ReportAvailabilityInitial());

  final ReportService reportService;

  Future<void> checkAvailability(String breedId) async {
    emit(ReportAvailabilityLoading());
    try {
      final data = await reportService.fetchExistingReport(breedId);

      if (data != null) {
        final report = BreedReport.fromJson(data);
        emit(ReportAvailable(report: report));
      } else {
        emit(ReportMissing());
      }
    } on Exception catch (_) {
      emit(ReportMissing());
    }
  }

  void setReportAvailable(BreedReport report) {
    emit(ReportAvailable(report: report));
  }
}
