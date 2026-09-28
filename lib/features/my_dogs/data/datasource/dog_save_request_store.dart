import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Keeps the idempotency key until the server confirms a profile save.
///
/// A callable may commit just before the connection drops. Persisting the key
/// lets a recreated form retry that same save instead of requesting a second
/// dog slot. Only a digest of the form values is stored on the device.
class DogSaveRequestStore {
  const DogSaveRequestStore();

  static const _prefix = 'my_dogs_pending_save_v1';

  String _key(String userId, String? dogId) =>
      '$_prefix/${Uri.encodeComponent(userId)}/${Uri.encodeComponent(dogId ?? 'new')}';

  Future<String> requestIdFor({
    required String userId,
    required String? dogId,
    required String fingerprint,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final key = _key(userId, dogId);
    final digest = sha256.convert(utf8.encode(fingerprint)).toString();
    final existing = _read(preferences.getString(key));
    if (existing != null && existing.digest == digest) {
      return existing.requestId;
    }

    final requestId = const Uuid().v4();
    final stored = await preferences.setString(
      key,
      jsonEncode({'digest': digest, 'requestId': requestId}),
    );
    if (!stored) {
      throw StateError('Could not persist the pending dog save.');
    }
    return requestId;
  }

  Future<void> clear({
    required String userId,
    required String? dogId,
    required String requestId,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final key = _key(userId, dogId);
    if (_read(preferences.getString(key))?.requestId == requestId) {
      await preferences.remove(key);
    }
  }

  ({String digest, String requestId})? _read(String? raw) {
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final digest = decoded['digest'];
      final requestId = decoded['requestId'];
      if (digest is! String ||
          !RegExp(r'^[0-9a-f]{64}$').hasMatch(digest) ||
          requestId is! String ||
          !RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ).hasMatch(requestId)) {
        return null;
      }
      return (digest: digest, requestId: requestId);
    } on FormatException {
      return null;
    }
  }
}
