import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/adoption_filter.dart';
import '../entities/adoption_offer.dart';
import '../repositories/adoption_repository.dart';

class GetAdoptionOffers
    implements UseCase<List<AdoptionOffer>, GetAdoptionOffersParams> {
  const GetAdoptionOffers(this._repository);

  final AdoptionRepository _repository;

  @override
  Future<Either<Failure, List<AdoptionOffer>>> call(
      GetAdoptionOffersParams params) {
    return _repository.getOffers(params.filter, cursor: params.cursor);
  }
}

class GetAdoptionOffersParams {
  const GetAdoptionOffersParams({required this.filter, this.cursor});

  final AdoptionFilter filter;
  final String? cursor;
}
