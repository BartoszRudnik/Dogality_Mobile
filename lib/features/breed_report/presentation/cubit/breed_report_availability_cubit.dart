import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/repositories/breed_report_availability_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'breed_report_availability_state.dart';

class BreedReportAvailabilityCubit
    extends Cubit<BreedReportAvailabilityState> {
  BreedReportAvailabilityCubit({
    required BreedReportAvailabilityRepository
    breedReportAvailabilityRepository,
  }) : _breedReportAvailabilityRepository =
           breedReportAvailabilityRepository,
       super(BreedReportAvailabilityInitial());

  final BreedReportAvailabilityRepository
  _breedReportAvailabilityRepository;

  Future<void> checkBreedReportAvailability(String breedId) async {
    emit(BreedReportAvailabilityLoading());

    final result = await _breedReportAvailabilityRepository
        .checkBreedReportAvailability(
          breedId,
        );

    switch (result) {
      case Success(value: final report):
        emit(BreedReportAvailable(report: report));
      case Failure():
        emit(BreedReportMissing());
    }
  }

  void setBreedReportAvailable(BreedReport report) {
    emit(BreedReportAvailable(report: report));
  }
}
