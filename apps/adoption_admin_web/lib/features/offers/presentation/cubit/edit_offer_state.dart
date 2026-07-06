part of 'edit_offer_cubit.dart';

enum EditOfferStatus {
  initial,
  submitting,
  success,
  failure,
}

class EditOfferState extends Equatable {
  const EditOfferState({
    this.status = EditOfferStatus.initial,
    this.errorMessage,
  });

  final EditOfferStatus status;
  final String? errorMessage;

  EditOfferState copyWith({
    EditOfferStatus? status,
    String? errorMessage,
  }) {
    return EditOfferState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}

