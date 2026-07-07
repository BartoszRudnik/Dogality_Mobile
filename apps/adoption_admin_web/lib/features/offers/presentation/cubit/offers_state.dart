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
    this.successMessage,
  });

  final OffersStatus status;
  final List<AdoptionOfferVm> items;
  final String? errorMessage;
  final String? successMessage;

  OffersState copyWith({
    OffersStatus? status,
    List<AdoptionOfferVm>? items,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccessMessage = false,
  }) {
    return OffersState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccessMessage ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage, successMessage];
}
