part of 'explore_cubit.dart';

abstract class ExploreState extends Equatable {
  @override
  List<Object> get props => [];
}

class ExploreLoading extends ExploreState {}

class ExploreError extends ExploreState {
  ExploreError(this.message);
  final String message;
  @override
  List<Object> get props => [message];
}

class ExploreLoaded extends ExploreState {
  ExploreLoaded({
    required this.allBreeds,
    required this.filteredBreeds,
    this.selectedIds = const {},
    this.isSelectionMode = false,
    this.searchQuery = '',
    this.filter = const BreedFilter(),
  });

  final List<Breed> allBreeds;
  final List<Breed> filteredBreeds;
  final Set<String> selectedIds;
  final bool isSelectionMode;
  final String searchQuery;
  final BreedFilter filter;

  ExploreLoaded copyWith({
    List<Breed>? allBreeds,
    List<Breed>? filteredBreeds,
    Set<String>? selectedIds,
    bool? isSelectionMode,
    String? searchQuery,
    BreedFilter? filter,
  }) => ExploreLoaded(
    allBreeds: allBreeds ?? this.allBreeds,
    filteredBreeds: filteredBreeds ?? this.filteredBreeds,
    selectedIds: selectedIds ?? this.selectedIds,
    isSelectionMode: isSelectionMode ?? this.isSelectionMode,
    searchQuery: searchQuery ?? this.searchQuery,
    filter: filter ?? this.filter,
  );

  @override
  List<Object> get props => [
    allBreeds,
    filteredBreeds,
    selectedIds,
    isSelectionMode,
    searchQuery,
    filter,
  ];
}
