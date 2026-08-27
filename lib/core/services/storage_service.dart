import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PendingCreditPurchase {
  const PendingCreditPurchase({
    required this.userId,
    required this.packageId,
    required this.previousCredits,
    required this.analyticsSource,
    required this.purchasedAt,
  });

  factory PendingCreditPurchase.fromJson(Map<String, dynamic> json) {
    final userId = json['userId'];
    final packageId = json['packageId'];
    final previousCredits = json['previousCredits'];
    final analyticsSource = json['analyticsSource'];
    final purchasedAt = json['purchasedAt'];

    if (userId is! String ||
        userId.isEmpty ||
        packageId is! String ||
        packageId.isEmpty ||
        previousCredits is! num ||
        previousCredits < 0 ||
        analyticsSource is! String ||
        analyticsSource.isEmpty ||
        purchasedAt is! String) {
      throw const FormatException('Invalid pending credit purchase.');
    }

    final parsedPurchaseDate = DateTime.tryParse(purchasedAt);
    if (parsedPurchaseDate == null) {
      throw const FormatException('Invalid pending credit purchase date.');
    }

    return PendingCreditPurchase(
      userId: userId,
      packageId: packageId,
      previousCredits: previousCredits.toInt(),
      analyticsSource: analyticsSource,
      purchasedAt: parsedPurchaseDate,
    );
  }

  final String userId;
  final String packageId;
  final int previousCredits;
  final String analyticsSource;
  final DateTime purchasedAt;

  Map<String, Object> toJson() => {
    'userId': userId,
    'packageId': packageId,
    'previousCredits': previousCredits,
    'analyticsSource': analyticsSource,
    'purchasedAt': purchasedAt.toIso8601String(),
  };
}

class StorageService {
  static const String _keyOnboardingSeen = 'onboarding_seen';
  static const String _keyRecentlyViewedBreedIds = 'recently_viewed_breed_ids';
  static const String _keyPendingCreditPurchasePrefix =
      'pending_credit_purchase_';
  static const int _recentlyViewedBreedsLimit = 6;
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get isOnboardingSeen => _prefs.getBool(_keyOnboardingSeen) ?? false;

  Future<void> setOnboardingSeen() async {
    await _prefs.setBool(_keyOnboardingSeen, true);
  }

  Future<void> clearOnboarding() async {
    await _prefs.remove(_keyOnboardingSeen);
  }

  List<String> get recentlyViewedBreedIds =>
      _prefs.getStringList(_keyRecentlyViewedBreedIds) ?? const [];

  Future<List<String>> addRecentlyViewedBreed(String breedId) async {
    final updatedIds = [
      breedId,
      ...recentlyViewedBreedIds.where((id) => id != breedId),
    ].take(_recentlyViewedBreedsLimit).toList();

    await _prefs.setStringList(_keyRecentlyViewedBreedIds, updatedIds);
    return updatedIds;
  }

  PendingCreditPurchase? pendingCreditPurchaseForUser(String userId) {
    final encodedPurchase = _prefs.getString(_pendingCreditPurchaseKey(userId));
    if (encodedPurchase == null) return null;

    try {
      final decodedPurchase = jsonDecode(encodedPurchase);
      if (decodedPurchase is! Map<String, dynamic>) return null;

      final purchase = PendingCreditPurchase.fromJson(decodedPurchase);
      return purchase.userId == userId ? purchase : null;
    } on Object {
      return null;
    }
  }

  Future<void> savePendingCreditPurchase(PendingCreditPurchase purchase) async {
    await _prefs.setString(
      _pendingCreditPurchaseKey(purchase.userId),
      jsonEncode(purchase.toJson()),
    );
  }

  Future<void> clearPendingCreditPurchase({required String userId}) async {
    final pendingPurchase = pendingCreditPurchaseForUser(userId);
    if (pendingPurchase == null) return;

    await _prefs.remove(_pendingCreditPurchaseKey(userId));
  }

  String _pendingCreditPurchaseKey(String userId) =>
      '$_keyPendingCreditPurchasePrefix$userId';
}
