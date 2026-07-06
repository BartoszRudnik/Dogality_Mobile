import 'package:adoption_admin_web/features/offers/data/offers_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'create_offer_state.dart';

class CreateOfferCubit extends Cubit<CreateOfferState> {
  CreateOfferCubit(this._repository) : super(const CreateOfferState());

  final OffersRepository _repository;

  Future<void> submit({
    required String shelterId,
    required String dogName,
    required List<String> breedTags,
    required int ageYears,
    required int ageMonths,
    required String size,
    required String sex,
    required String city,
    required String region,
    required List<String> temperamentTags,
    String? description,
    String? healthNotes,
  }) async {
    try {
      emit(state.copyWith(status: CreateOfferStatus.submitting));

      await _repository.createOffer(
        shelterId: shelterId,
        dogName: dogName,
        breedTags: breedTags,
        ageYears: ageYears,
        ageMonths: ageMonths,
        size: size,
        sex: sex,
        city: city,
        region: region,
        temperamentTags: temperamentTags,
        description: description,
        healthNotes: healthNotes,
      );

      emit(state.copyWith(status: CreateOfferStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: CreateOfferStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void reset() {
    emit(const CreateOfferState());
  }
}
