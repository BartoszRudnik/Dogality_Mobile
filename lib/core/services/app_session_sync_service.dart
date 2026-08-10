import 'dart:async';

import 'package:dogality/core/services/purchase_service.dart';
import 'package:dogality/features/auth/domain/repositories/auth_repository.dart';

/// Keeps the Firebase identity aligned with the RevenueCat app user ID.
///
/// This work must never hold up application startup. Failures are expected when
/// the device is offline and are retried after connectivity returns.
class AppSessionSyncService {
  AppSessionSyncService({
    required PurchaseService purchaseService,
    required AuthRepository authRepository,
  }) : _purchaseService = purchaseService,
       _authRepository = authRepository;

  static const _syncTimeout = Duration(seconds: 15);

  final PurchaseService _purchaseService;
  final AuthRepository _authRepository;
  Future<void>? _inFlight;

  Future<void> sync() {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight;

    final syncFuture = _safelySync();
    _inFlight = syncFuture;
    syncFuture.whenComplete(() {
      if (identical(_inFlight, syncFuture)) {
        _inFlight = null;
      }
    }).ignore();

    return syncFuture;
  }

  Future<void> _safelySync() async {
    try {
      await _purchaseService.init().timeout(_syncTimeout);
      await _authRepository.signInWithRevenueCat().timeout(_syncTimeout);
    } on Object catch (_) {
      // A missing connection or a temporarily unavailable billing backend must
      // not prevent the user from using the app. The next sync retries later.
    }
  }
}
