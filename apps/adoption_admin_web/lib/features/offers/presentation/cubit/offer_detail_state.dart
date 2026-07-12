part of 'offer_detail_cubit.dart';

enum OfferDetailStatus {
  initial,
  loading,
  success,
  failure,
  updatingPhotos,
  deleting,
  deleted,
}

class OfferDetailState extends Equatable {
  const OfferDetailState({
    this.status = OfferDetailStatus.initial,
    this.offer,
    this.errorMessage,
    this.deleteSuccess = false,
  });

  final OfferDetailStatus status;
  final AdoptionOfferDetailVm? offer;
  final String? errorMessage;
  final bool deleteSuccess;

  OfferDetailState copyWith({
    OfferDetailStatus? status,
    AdoptionOfferDetailVm? offer,
    String? errorMessage,
    bool? deleteSuccess,
    bool clearError = false,
    bool clearDeleteSuccess = false,
  }) {
    return OfferDetailState(
      status: status ?? this.status,
      offer: offer ?? this.offer,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      deleteSuccess: clearDeleteSuccess ? false : (deleteSuccess ?? this.deleteSuccess),
    );
  }

  @override
  List<Object?> get props => [status, offer, errorMessage, deleteSuccess];
}
