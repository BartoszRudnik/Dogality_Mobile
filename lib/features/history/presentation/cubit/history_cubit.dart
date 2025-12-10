import 'dart:async';

import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({required this.repository}) : super(HistoryLoading()) {
    _subscribeToHistory();
  }
  final HistoryRepository repository;
  StreamSubscription<List<QuizResult>>? _subscription;

  void _subscribeToHistory() {
    _subscription = repository.watchHistory().listen((results) {
      if (results.isEmpty) {
        emit(HistoryEmpty());
      } else {
        emit(HistoryLoaded(results));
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
