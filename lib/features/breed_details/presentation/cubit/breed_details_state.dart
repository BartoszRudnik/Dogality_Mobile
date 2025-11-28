part of 'breed_details_cubit.dart';

abstract class BreedDetailsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BreedDetailsInitial extends BreedDetailsState {}

class BreedDetailsLoaded extends BreedDetailsState {
  final bool isFavorite;
  final int? favoriteId;

  BreedDetailsLoaded({required this.isFavorite, this.favoriteId});

  @override
  List<Object?> get props => [isFavorite, favoriteId];
}
