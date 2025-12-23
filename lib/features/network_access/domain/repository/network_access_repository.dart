import 'package:dogality/features/network_access/domain/entities/network_access_status.dart';

abstract interface class NetworkRepository {
  Stream<NetworkAccessStatus> get onStatusChanged;
  Future<NetworkAccessStatus> get currentStatus;
}
