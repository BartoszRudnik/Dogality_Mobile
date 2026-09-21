import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/usecases/get_adoption_offers.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'adoption_list_state.dart';

class AdoptionListCubit extends Cubit<AdoptionListState> {
  AdoptionListCubit({
    required this.getAdoptionOffers,
    required this.analyticsService,
  }) : super(AdoptionListInitial());

  final GetAdoptionOffers getAdoptionOffers;
  final AnalyticsService analyticsService;

  AdoptionFilter _currentFilter = const AdoptionFilter.empty();

  bool _hasLoadedOnce = false;

  Future<void> loadIfNeeded(AdoptionFilter filter) async {
    if (_hasLoadedOnce) return;
    _hasLoadedOnce = true;
    await load(filter);
  }

  Future<void> load(AdoptionFilter filter) async {
    _currentFilter = filter;
    emit(AdoptionListLoading());
    await analyticsService.logScreenView(screenName: 'adoption_list');

    final result = await getAdoptionOffers(
      GetAdoptionOffersParams(filter: filter),
    );

    switch (result) {
      case Success(value: final offers):
        emit(
          AdoptionListLoaded(
            offers: offers,
            filter: filter,
            hasMore: offers.length >= 20,
          ),
        );

      case Failure(error: final failure):
        emit(
          AdoptionListError(failure.message),
        );
    }
  }

  Future<void> refresh() => load(_currentFilter);

  Future<void> loadMore() async {
    final current = state;
    if (current is! AdoptionListLoaded || current.isLoadingMore || !current.hasMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));

    final lastId = current.offers.isNotEmpty ? current.offers.last.id : null;
    final result = await getAdoptionOffers(
      GetAdoptionOffersParams(filter: _currentFilter, cursor: lastId),
    );

    switch (result) {
      case Success(value: final more):
        emit(
          current.copyWith(
            offers: [...current.offers, ...more],
            hasMore: more.length >= 20,
            isLoadingMore: false,
          ),
        );
      case Failure(error: final _):
        emit(
          current.copyWith(isLoadingMore: false),
        );
    }
  }
}
