import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/adoption_offer.dart';
import '../repositories/adoption_repository.dart';

class GetRecommendedOffersForBreed
    implements UseCase<List<AdoptionOffer>, GetRecommendedOffersParams> {
  const GetRecommendedOffersForBreed(this._repository);

  final AdoptionRepository _repository;

  @override
  Future<Either<Failure, List<AdoptionOffer>>> call(
      GetRecommendedOffersParams params) {
    return _repository.getOffersForBreedTag(params.breedTag,
        limit: params.limit);
  }
}

class GetRecommendedOffersParams {
  const GetRecommendedOffersParams({required this.breedTag, this.limit = 5});

  final String breedTag;
  final int limit;
}
