import 'package:adoption_admin_web/features/offers/data/offers_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'edit_offer_state.dart';

class EditOfferCubit extends Cubit<EditOfferState> {
  EditOfferCubit(this._repository) : super(const EditOfferState());

  final OffersRepository _repository;

  Future<void> submit({
    required String offerId,
    required String dogName,
    required List<String> breedTags,
    required int ageYears,
    required int ageMonths,
    required String size,
    required String sex,
    required String city,
    required String region,
    required List<String> temperamentTags,
    required String status,
    String? description,
    String? healthNotes,
  }) async {
    try {
      emit(state.copyWith(status: EditOfferStatus.submitting));

      await _repository.updateOfferDetails(
        offerId: offerId,
        dogName: dogName,
        breedTags: breedTags,
        ageYears: ageYears,
        ageMonths: ageMonths,
        size: size,
        sex: sex,
        city: city,
        region: region,
        temperamentTags: temperamentTags,
        status: status,
        description: description,
        healthNotes: healthNotes,
      );

      emit(state.copyWith(status: EditOfferStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: EditOfferStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
