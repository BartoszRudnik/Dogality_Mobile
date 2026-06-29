import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';

class GetRecommendedOffersForBreed {
  const GetRecommendedOffersForBreed(this._repository);

  final AdoptionRepository _repository;

  Future<Result<List<AdoptionOffer>, AppFailure>> call(GetRecommendedOffersParams params) {
    return _repository.getOffersForBreedTag(params.breedTag, limit: params.limit);
  }
}

class GetRecommendedOffersParams {
  const GetRecommendedOffersParams({required this.breedTag, this.limit = 5});

  final String breedTag;
  final int limit;
}
