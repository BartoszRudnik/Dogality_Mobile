import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'adoption_filter_state.dart';

class AdoptionFilterCubit extends Cubit<AdoptionFilterState> {
  AdoptionFilterCubit() : super(const AdoptionFilterState());

  void updateFilter(AdoptionFilter filter) => emit(AdoptionFilterState(filter: filter));

  void resetFilter() => emit(const AdoptionFilterState());
}
