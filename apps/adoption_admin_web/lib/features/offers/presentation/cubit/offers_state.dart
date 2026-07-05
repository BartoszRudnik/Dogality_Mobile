part of 'offers_cubit.dart';

enum OffersStatus {
  initial,
  loading,
  success,
  failure,
}

class OffersState extends Equatable {
  const OffersState({
    this.status = OffersStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final OffersStatus status;
  final List<AdoptionOfferVm> items;
  final String? errorMessage;

  OffersState copyWith({
    OffersStatus? status,
    List<AdoptionOfferVm>? items,
    String? errorMessage,
  }) {
    return OffersState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}
