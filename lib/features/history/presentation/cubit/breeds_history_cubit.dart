import 'dart:async';

import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/breeds_history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'breeds_history_state.dart';

class BreedsHistoryCubit extends Cubit<BreedsHistoryState> {
  BreedsHistoryCubit({required this.repository}) : super(BreedsHistoryLoading()) {
    _subscribeToHistory();
  }
  final BreedsHistoryRepository repository;
  StreamSubscription<List<QuizResult>>? _subscription;

  void _subscribeToHistory() {
    _subscription = repository.watchHistory().listen((results) {
      if (results.isEmpty) {
        emit(BreedsHistoryEmpty());
      } else {
        emit(BreedsHistoryLoaded(results));
      }
    });
  }

  Future<void> add(QuizResult result) async {
    await repository.saveResult(result);
  }

  Future<void> clearById(int id) async {
    await repository.deleteResult(id);
  }

  Future<void> clearAll() async {
    await repository.clearAll();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
