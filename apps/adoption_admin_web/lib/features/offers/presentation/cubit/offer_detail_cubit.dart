import 'package:adoption_admin_web/features/offers/data/offers_repository.dart';
import 'package:adoption_admin_web/features/offers/domain/adoption_offer_detail_vm.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'offer_detail_state.dart';

class OfferDetailCubit extends Cubit<OfferDetailState> {
  OfferDetailCubit(this._repository) : super(const OfferDetailState());

  final OffersRepository _repository;

  Future<void> load(String offerId) async {
    try {
      emit(state.copyWith(status: OfferDetailStatus.loading));

      final offer = await _repository.getOfferById(offerId);

      emit(
        state.copyWith(
          status: OfferDetailStatus.success,
          offer: offer,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OfferDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> setPrimaryPhoto({
    required String offerId,
    required int index,
  }) async {
    final offer = state.offer;
    if (offer == null) return;

    try {
      emit(state.copyWith(status: OfferDetailStatus.updatingPhotos));

      await _repository.setPrimaryPhoto(
        offerId: offerId,
        currentPhotos: offer.photos,
        index: index,
      );

      await load(offerId);
    } catch (e) {
      emit(
        state.copyWith(
          status: OfferDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> movePhotoLeft({
    required String offerId,
    required int index,
  }) async {
    final offer = state.offer;
    if (offer == null) return;

    try {
      emit(state.copyWith(status: OfferDetailStatus.updatingPhotos));

      await _repository.movePhotoLeft(
        offerId: offerId,
        currentPhotos: offer.photos,
        index: index,
      );

      await load(offerId);
    } catch (e) {
      emit(
        state.copyWith(
          status: OfferDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> movePhotoRight({
    required String offerId,
    required int index,
  }) async {
    final offer = state.offer;
    if (offer == null) return;

    try {
      emit(state.copyWith(status: OfferDetailStatus.updatingPhotos));

      await _repository.movePhotoRight(
        offerId: offerId,
        currentPhotos: offer.photos,
        index: index,
      );

      await load(offerId);
    } catch (e) {
      emit(
        state.copyWith(
          status: OfferDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> removePhoto({
    required String offerId,
    required int index,
  }) async {
    final offer = state.offer;
    if (offer == null) return;

    try {
      emit(state.copyWith(status: OfferDetailStatus.updatingPhotos));

      await _repository.removePhoto(
        offerId: offerId,
        currentPhotos: offer.photos,
        index: index,
      );

      await load(offerId);
    } catch (e) {
      emit(
        state.copyWith(
          status: OfferDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
