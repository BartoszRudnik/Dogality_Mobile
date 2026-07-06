part of 'offer_detail_cubit.dart';

enum OfferDetailStatus {
  initial,
  loading,
  success,
  failure,
  updatingPhotos,
}

class OfferDetailState extends Equatable {
  const OfferDetailState({
    this.status = OfferDetailStatus.initial,
    this.offer,
    this.errorMessage,
  });

  final OfferDetailStatus status;
  final AdoptionOfferDetailVm? offer;
  final String? errorMessage;

  OfferDetailState copyWith({
    OfferDetailStatus? status,
    AdoptionOfferDetailVm? offer,
    String? errorMessage,
  }) {
    return OfferDetailState(
      status: status ?? this.status,
      offer: offer ?? this.offer,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, offer, errorMessage];
}
