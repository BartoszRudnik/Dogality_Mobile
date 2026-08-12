part of 'explore_cubit.dart';

abstract class ExploreState extends Equatable {
  const ExploreState();

  @override
  List<Object> get props => [];
}

class ExploreLoading extends ExploreState {}

class ExploreError extends ExploreState {
  const ExploreError();
}

class ExploreLoaded extends ExploreState {
  const ExploreLoaded({
    required this.allBreeds,
    required this.filteredBreeds,
    this.selectedIds = const {},
    this.isSelectionMode = false,
    this.searchQuery = '',
    this.filter = const BreedFilter(),
    this.savedBreedIds = const {},
    this.unlockedReportBreedIds = const {},
    this.recentlyViewedBreedIds = const [],
    this.latestQuizMatches = const [],
  });

  final List<Breed> allBreeds;
  final List<Breed> filteredBreeds;
  final Set<String> selectedIds;
  final bool isSelectionMode;
  final String searchQuery;
  final BreedFilter filter;
  final Set<String> savedBreedIds;
  final Set<String> unlockedReportBreedIds;
  final List<String> recentlyViewedBreedIds;
  final List<QuizMatch> latestQuizMatches;

  ExploreLoaded copyWith({
    List<Breed>? allBreeds,
    List<Breed>? filteredBreeds,
    Set<String>? selectedIds,
    bool? isSelectionMode,
    String? searchQuery,
    BreedFilter? filter,
    Set<String>? savedBreedIds,
    Set<String>? unlockedReportBreedIds,
    List<String>? recentlyViewedBreedIds,
    List<QuizMatch>? latestQuizMatches,
  }) => ExploreLoaded(
    allBreeds: allBreeds ?? this.allBreeds,
    filteredBreeds: filteredBreeds ?? this.filteredBreeds,
    selectedIds: selectedIds ?? this.selectedIds,
    isSelectionMode: isSelectionMode ?? this.isSelectionMode,
    searchQuery: searchQuery ?? this.searchQuery,
    filter: filter ?? this.filter,
    savedBreedIds: savedBreedIds ?? this.savedBreedIds,
    unlockedReportBreedIds:
        unlockedReportBreedIds ?? this.unlockedReportBreedIds,
    recentlyViewedBreedIds:
        recentlyViewedBreedIds ?? this.recentlyViewedBreedIds,
    latestQuizMatches: latestQuizMatches ?? this.latestQuizMatches,
  );

  @override
  List<Object> get props => [
    allBreeds,
    filteredBreeds,
    selectedIds,
    isSelectionMode,
    searchQuery,
    filter,
    savedBreedIds,
    unlockedReportBreedIds,
    recentlyViewedBreedIds,
    latestQuizMatches,
  ];
}
