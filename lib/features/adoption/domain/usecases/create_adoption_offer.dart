import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';

class CreateAdoptionOffer {
  const CreateAdoptionOffer(this._repository);

  final AdoptionRepository _repository;

  Future<Result<void, AppFailure>> call(AdoptionOfferDraft draft) => _repository.createOffer(draft);
}
