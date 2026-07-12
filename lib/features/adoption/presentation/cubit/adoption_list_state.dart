part of 'adoption_list_cubit.dart';

abstract class AdoptionListState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AdoptionListInitial extends AdoptionListState {}

class AdoptionListLoading extends AdoptionListState {}

class AdoptionListError extends AdoptionListState {
  AdoptionListError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class AdoptionListLoaded extends AdoptionListState {
  AdoptionListLoaded({
    required this.offers,
    required this.filter,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  final List<AdoptionOffer> offers;
  final AdoptionFilter filter;
  final bool hasMore;
  final bool isLoadingMore;

  AdoptionListLoaded copyWith({
    List<AdoptionOffer>? offers,
    AdoptionFilter? filter,
    bool? hasMore,
    bool? isLoadingMore,
  }) => AdoptionListLoaded(
    offers: offers ?? this.offers,
    filter: filter ?? this.filter,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [offers, filter, hasMore, isLoadingMore];
}
