import 'package:adoption_admin_web/features/offers/data/offers_repository.dart';
import 'package:adoption_admin_web/features/offers/data/photo_upload_repository.dart';
import 'package:adoption_admin_web/features/offers/domain/adoption_offer_detail_vm.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'offer_detail_state.dart';

class OfferDetailCubit extends Cubit<OfferDetailState> {
  OfferDetailCubit(
    this._offersRepository,
    this._photoUploadRepository,
  ) : super(const OfferDetailState());

  final OffersRepository _offersRepository;
  final PhotoUploadRepository _photoUploadRepository;

  Future<void> load(String offerId) async {
    try {
      emit(
        state.copyWith(
          status: OfferDetailStatus.loading,
          clearError: true,
          clearDeleteSuccess: true,
        ),
      );

      final offer = await _offersRepository.getOfferById(offerId);

      emit(
        state.copyWith(
          status: OfferDetailStatus.success,
          offer: offer,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OfferDetailStatus.failure,
          errorMessage: e.toString(),
          clearDeleteSuccess: true,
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
      emit(
        state.copyWith(
          status: OfferDetailStatus.updatingPhotos,
          clearError: true,
          clearDeleteSuccess: true,
        ),
      );
      await _offersRepository.setPrimaryPhoto(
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
          clearDeleteSuccess: true,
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
      emit(
        state.copyWith(
          status: OfferDetailStatus.updatingPhotos,
          clearError: true,
          clearDeleteSuccess: true,
        ),
      );
      await _offersRepository.movePhotoLeft(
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
          clearDeleteSuccess: true,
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
      emit(
        state.copyWith(
          status: OfferDetailStatus.updatingPhotos,
          clearError: true,
          clearDeleteSuccess: true,
        ),
      );
      await _offersRepository.movePhotoRight(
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
          clearDeleteSuccess: true,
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
      emit(
        state.copyWith(
          status: OfferDetailStatus.updatingPhotos,
          clearError: true,
          clearDeleteSuccess: true,
        ),
      );

      await _photoUploadRepository.removePhotoPermanently(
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
          clearDeleteSuccess: true,
        ),
      );
    }
  }

  Future<void> deleteOffer(String offerId) async {
    try {
      emit(
        state.copyWith(
          status: OfferDetailStatus.deleting,
          clearError: true,
          clearDeleteSuccess: true,
        ),
      );

      await _offersRepository.deleteOffer(offerId);

      emit(
        state.copyWith(
          status: OfferDetailStatus.deleted,
          offer: null,
          deleteSuccess: true,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OfferDetailStatus.failure,
          errorMessage: e.toString(),
          clearDeleteSuccess: true,
        ),
      );
    }
  }
}
