import 'dart:async';

import 'package:dogality/features/network_access/domain/entities/network_access_status.dart';
import 'package:dogality/features/network_access/domain/repository/network_access_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NetworkCubit extends Cubit<NetworkAccessStatus> {
  NetworkCubit({
    required NetworkAccessRepository networkRepository,
  }) : _networkRepository = networkRepository,
       super(NetworkAccessStatus.initial) {
    _monitorConnection();
  }

  final NetworkAccessRepository _networkRepository;
  StreamSubscription<NetworkAccessStatus>? _statusSubscription;

  void _monitorConnection() {
    _statusSubscription?.cancel().ignore();

    _statusSubscription = _networkRepository.onStatusChanged.listen(
      emit,
      onError: (error) {
        emit(NetworkAccessStatus.disconnected);
      },
    );
  }

  @override
  Future<void> close() {
    _statusSubscription?.cancel().ignore();
    return super.close();
  }
}
