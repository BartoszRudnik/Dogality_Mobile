import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/report_service.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'report_state.dart';

class ReportCubit extends Cubit<ReportState> {
  ReportCubit({required this.reportService, required this.analyticsService})
    : super(ReportInitial());

  final ReportService reportService;
  final AnalyticsService analyticsService;

  Future<void> generateReport({
    required String breedName,
    required String breedId,
  }) async {
    emit(ReportLoading());
    try {
      final data = await reportService.generateReport(
        breedName: breedName,
        breedId: breedId,
      );

      final report = BreedReport.fromJson(data);

      await analyticsService.logReportGenerated(
        breedId: breedId,
        breedName: breedName,
      );

      emit(ReportLoaded(report));
    } on Exception catch (_) {
      emit(ReportError('Failed to generate report. Please try again.'));
    }
  }

  void setLoadedReport(BreedReport report) {
    emit(ReportLoaded(report));
  }
}
