import 'dart:async';

import 'package:dogality/features/network_access/domain/entities/network_access_status.dart';
import 'package:dogality/features/network_access/domain/repository/network_access_repository.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class NetworkAccessRepositoryImpl implements NetworkAccessRepository {
  NetworkAccessRepositoryImpl({
    required InternetConnection connectionChecker,
  }) : _connectionChecker = connectionChecker;
  final InternetConnection _connectionChecker;

  @override
  Stream<NetworkAccessStatus> get onStatusChanged {
    return _connectionChecker.onStatusChange.map(
      (InternetStatus status) {
        switch (status) {
          case InternetStatus.connected:
            return NetworkAccessStatus.connected;
          case InternetStatus.disconnected:
            return NetworkAccessStatus.disconnected;
        }
      },
    ).distinct();
  }

  @override
  Future<NetworkAccessStatus> get currentStatus async {
    final hasInternet = await _connectionChecker.hasInternetAccess;
    return hasInternet
        ? NetworkAccessStatus.connected
        : NetworkAccessStatus.disconnected;
  }
}
