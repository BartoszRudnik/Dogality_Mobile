import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';

class UpdateAdoptionOfferStatus {
  const UpdateAdoptionOfferStatus(this._repository);

  final AdoptionRepository _repository;

  Future<Result<void, AppFailure>> call(UpdateAdoptionOfferStatusParams params) =>
      _repository.updateOfferStatus(params.offerId, params.status);
}

class UpdateAdoptionOfferStatusParams {
  const UpdateAdoptionOfferStatusParams({required this.offerId, required this.status});

  final String offerId;
  final AdoptionStatus status;
}
