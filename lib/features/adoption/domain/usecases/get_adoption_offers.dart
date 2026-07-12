import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';

class GetAdoptionOffers {
  const GetAdoptionOffers(this._repository);

  final AdoptionRepository _repository;

  Future<Result<List<AdoptionOffer>, AppFailure>> call(GetAdoptionOffersParams params) {
    return _repository.getOffers(params.filter, cursor: params.cursor);
  }
}

class GetAdoptionOffersParams {
  const GetAdoptionOffersParams({required this.filter, this.cursor});

  final AdoptionFilter filter;
  final String? cursor;
}
