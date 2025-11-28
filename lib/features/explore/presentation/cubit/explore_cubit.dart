import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  final BreedsRepository repository;

  ExploreCubit({required this.repository}) : super(ExploreLoading()) {
    _loadBreeds();
  }

  Future<void> _loadBreeds() async {
    try {
      final breeds = await repository.getBreeds();
      breeds.sort((a, b) => a.name.compareTo(b.name));
      emit(ExploreLoaded(allBreeds: breeds, filteredBreeds: breeds));
    } catch (e) {
      emit(ExploreError("Failed to load breeds: $e"));
    }
  }

  void searchBreeds(String query) {
    final currentState = state;
    if (currentState is! ExploreLoaded) {
      return;
    }

    if (query.isEmpty) {
      emit(currentState.copyWith(filteredBreeds: currentState.allBreeds));
      return;
    }

    final filtered = currentState.allBreeds.where((breed) {
      return breed.name.toLowerCase().contains(query.toLowerCase());
    }).toList();

    emit(currentState.copyWith(filteredBreeds: filtered));
  }

  void toggleSelectionMode() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    final newMode = !currentState.isSelectionMode;
    emit(
      currentState.copyWith(
        isSelectionMode: newMode,
        selectedIds: newMode ? currentState.selectedIds : {},
      ),
    );
  }

  void toggleBreedSelection(String breedId) {
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    final newSelection = Set<String>.from(currentState.selectedIds);

    if (newSelection.contains(breedId)) {
      newSelection.remove(breedId);
    } else {
      if (newSelection.length >= 2) {
        return;
      }
      newSelection.add(breedId);
    }

    emit(currentState.copyWith(selectedIds: newSelection));
  }

  List<Breed> getSelectedBreeds() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return [];

    return currentState.allBreeds
        .where((b) => currentState.selectedIds.contains(b.id))
        .toList();
  }
}
