part of 'create_offer_cubit.dart';

enum CreateOfferStatus {
  initial,
  submitting,
  success,
  failure,
}

class CreateOfferState extends Equatable {
  const CreateOfferState({
    this.status = CreateOfferStatus.initial,
    this.errorMessage,
  });

  final CreateOfferStatus status;
  final String? errorMessage;

  CreateOfferState copyWith({
    CreateOfferStatus? status,
    String? errorMessage,
  }) {
    return CreateOfferState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}
