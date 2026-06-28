import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/adoption_offer.dart';
import '../repositories/adoption_repository.dart';

class GetAdoptionOffer implements UseCase<AdoptionOffer, String> {
  const GetAdoptionOffer(this._repository);

  final AdoptionRepository _repository;

  @override
  Future<Either<Failure, AdoptionOffer>> call(String offerId) =>
      _repository.getOffer(offerId);
}
