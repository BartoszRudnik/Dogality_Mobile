part of 'adoption_filter_cubit.dart';

class AdoptionFilterState extends Equatable {
  const AdoptionFilterState({this.filter = const AdoptionFilter.empty()});

  final AdoptionFilter filter;

  @override
  List<Object> get props => [filter];
}
