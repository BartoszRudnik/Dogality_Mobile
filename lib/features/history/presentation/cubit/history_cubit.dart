import 'dart:async';

import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final HistoryRepository _repository;
  StreamSubscription? _subscription;

  HistoryCubit(this._repository) : super(HistoryLoading()) {
    _subscribeToHistory();
  }

  void _subscribeToHistory() {
    _subscription = _repository.watchHistory().listen((results) {
      if (results.isEmpty) {
        emit(HistoryEmpty());
      } else {
        emit(HistoryLoaded(results));
      }
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
