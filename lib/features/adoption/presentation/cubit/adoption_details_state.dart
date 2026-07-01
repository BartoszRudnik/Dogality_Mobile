part of 'adoption_details_cubit.dart';

abstract class AdoptionDetailsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AdoptionDetailsInitial extends AdoptionDetailsState {}

class AdoptionDetailsLoading extends AdoptionDetailsState {}

class AdoptionDetailsError extends AdoptionDetailsState {
  AdoptionDetailsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class AdoptionDetailsLoaded extends AdoptionDetailsState {
  AdoptionDetailsLoaded({required this.offer});
  final AdoptionOffer offer;

  @override
  List<Object?> get props => [offer];
}
