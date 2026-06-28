import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/adoption_offer.dart';
import '../repositories/adoption_repository.dart';

class UpdateAdoptionOfferStatus
    implements UseCase<void, UpdateAdoptionOfferStatusParams> {
  const UpdateAdoptionOfferStatus(this._repository);

  final AdoptionRepository _repository;

  @override
  Future<Either<Failure, void>> call(UpdateAdoptionOfferStatusParams params) =>
      _repository.updateOfferStatus(params.offerId, params.status);
}

class UpdateAdoptionOfferStatusParams {
  const UpdateAdoptionOfferStatusParams(
      {required this.offerId, required this.status});

  final String offerId;
  final AdoptionStatus status;
}
