import 'package:adoption_admin_web/features/offers/data/offers_repository.dart';
import 'package:adoption_admin_web/features/offers/domain/adoption_offer_vm.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'offers_state.dart';

class OffersCubit extends Cubit<OffersState> {
  OffersCubit(this._repository) : super(const OffersState());

  final OffersRepository _repository;

  Future<void> loadOffers(String shelterId) async {
    try {
      emit(state.copyWith(status: OffersStatus.loading));

      final items = await _repository.getShelterOffers(shelterId);

      emit(
        state.copyWith(
          status: OffersStatus.success,
          items: items,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OffersStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> changeStatus({
    required String shelterId,
    required String offerId,
    required String status,
  }) async {
    await _repository.updateOfferStatus(
      offerId: offerId,
      status: status,
    );

    await loadOffers(shelterId);
  }

   Future<void> deleteOffer({
    required String shelterId,
    required String offerId,
  }) async {
    try {
      emit(
        state.copyWith(
          status: OffersStatus.loading,
          clearError: true,
          clearSuccessMessage: true,
        ),
      );

      await _repository.deleteOffer(offerId);
      final items = await _repository.getShelterOffers(shelterId);

      emit(
        state.copyWith(
          status: OffersStatus.success,
          items: items,
          successMessage: 'Offer deleted successfully.',
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OffersStatus.failure,
          errorMessage: e.toString(),
          clearSuccessMessage: true,
        ),
      );
    }
  }
}
