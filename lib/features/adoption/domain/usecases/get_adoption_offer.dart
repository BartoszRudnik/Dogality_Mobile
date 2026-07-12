import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';

class GetAdoptionOffer {
  const GetAdoptionOffer(this._repository);

  final AdoptionRepository _repository;

  Future<Result<AdoptionOffer, AppFailure>> call(String offerId) => _repository.getOffer(offerId);
}
