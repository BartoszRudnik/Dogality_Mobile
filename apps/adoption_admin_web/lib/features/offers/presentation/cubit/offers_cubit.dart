import 'package:adoption_admin_web/features/offers/domain/adoption_offer_vw.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'offers_state.dart';

class OffersCubit extends Cubit<OffersState> {
  OffersCubit() : super(const OffersState());

  Future<void> loadOffers() async {
    emit(state.copyWith(status: OffersStatus.loading));

    await Future<void>.delayed(const Duration(milliseconds: 400));

    emit(
      state.copyWith(
        status: OffersStatus.success,
        items: const [
          AdoptionOfferVm(
            id: '1',
            dogName: 'Burek',
            city: 'Warsaw',
            region: 'Mazowieckie',
            status: 'active',
            createdAtLabel: 'Today',
            photoUrl: null,
          ),
          AdoptionOfferVm(
            id: '2',
            dogName: 'Luna',
            city: 'Kraków',
            region: 'Małopolskie',
            status: 'reserved',
            createdAtLabel: 'Yesterday',
            photoUrl: null,
          ),
        ],
      ),
    );
  }
}
