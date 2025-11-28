import 'dart:async';

import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final HistoryRepository repository;
  StreamSubscription? _subscription;

  HistoryCubit({required this.repository}) : super(HistoryLoading()) {
    _subscribeToHistory();
  }

  void _subscribeToHistory() {
    _subscription = repository.watchHistory().listen((results) {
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
