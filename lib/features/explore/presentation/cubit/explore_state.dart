part of 'explore_cubit.dart';

abstract class ExploreState extends Equatable {
  @override
  List<Object> get props => [];
}

class ExploreLoading extends ExploreState {}

class ExploreError extends ExploreState {
  final String message;
  ExploreError(this.message);
  @override
  List<Object> get props => [message];
}

class ExploreLoaded extends ExploreState {
  final List<Breed> allBreeds;
  final List<Breed> filteredBreeds;
  final Set<String> selectedIds;
  final bool isSelectionMode;

  ExploreLoaded({
    required this.allBreeds,
    required this.filteredBreeds,
    this.selectedIds = const {},
    this.isSelectionMode = false,
  });

  ExploreLoaded copyWith({
    List<Breed>? allBreeds,
    List<Breed>? filteredBreeds,
    Set<String>? selectedIds,
    bool? isSelectionMode,
  }) => ExploreLoaded(
    allBreeds: allBreeds ?? this.allBreeds,
    filteredBreeds: filteredBreeds ?? this.filteredBreeds,
    selectedIds: selectedIds ?? this.selectedIds,
    isSelectionMode: isSelectionMode ?? this.isSelectionMode,
  );

  @override
  List<Object> get props => [
    allBreeds,
    filteredBreeds,
    selectedIds,
    isSelectionMode,
  ];
}
