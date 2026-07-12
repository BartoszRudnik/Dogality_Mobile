import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/usecases/get_adoption_offer.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'adoption_details_state.dart';

class AdoptionDetailsCubit extends Cubit<AdoptionDetailsState> {
  AdoptionDetailsCubit({
    required this.getAdoptionOffer,
    required this.analyticsService,
  }) : super(AdoptionDetailsInitial());

  final GetAdoptionOffer getAdoptionOffer;
  final AnalyticsService analyticsService;

  Future<void> load(String offerId) async {
    emit(AdoptionDetailsLoading());
    await analyticsService.logScreenView(screenName: 'adoption_details');

    final result = await getAdoptionOffer(offerId);

    switch (result) {
      case Success(value: final offer):
        emit(
          AdoptionDetailsLoaded(
            offer: offer,
          ),
        );

      case Failure(error: final failure):
        emit(
          AdoptionDetailsError(
            failure.message,
          ),
        );
    }
  }
}
