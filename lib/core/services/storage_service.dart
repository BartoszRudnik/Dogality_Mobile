import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PendingCreditPurchase {
  const PendingCreditPurchase({
    required this.userId,
    required this.packageId,
    required this.previousCredits,
    required this.analyticsSource,
    required this.purchasedAt,
    this.reportType = 'breed',
    this.transactionId,
  });

  factory PendingCreditPurchase.fromJson(Map<String, dynamic> json) {
    final userId = json['userId'];
    final packageId = json['packageId'];
    final previousCredits = json['previousCredits'];
    final analyticsSource = json['analyticsSource'];
    final purchasedAt = json['purchasedAt'];
    final reportType = json['reportType'];
    final transactionId = json['transactionId'];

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
      reportType: reportType is String && reportType.isNotEmpty
          ? reportType
          : analyticsSource.contains('comparison')
          ? 'comparison'
          : 'breed',
      transactionId: transactionId is String && transactionId.isNotEmpty
          ? transactionId
          : null,
    );
  }

  final String userId;
  final String packageId;
  final int previousCredits;
  final String analyticsSource;
  final DateTime purchasedAt;
  final String reportType;
  final String? transactionId;

  Map<String, Object> toJson() => {
    'userId': userId,
    'packageId': packageId,
    'previousCredits': previousCredits,
    'analyticsSource': analyticsSource,
    'purchasedAt': purchasedAt.toIso8601String(),
    'reportType': reportType,
    'transactionId': ?transactionId,
  };
}

class StorageService {
  static const String _keyOnboardingSeen = 'onboarding_seen';
  static const String _keyRecentlyViewedBreedIds = 'recently_viewed_breed_ids';
  static const String _keyPendingCreditPurchasePrefix =
      'pending_credit_purchase_';
  static const String _keyRecordedAnalyticsEvents = 'recorded_analytics_events';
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

  bool wasAnalyticsEventRecorded(String eventName, String stableId) {
    final key = analyticsEventKey(eventName, stableId);
    return _prefs.getStringList(_keyRecordedAnalyticsEvents)?.contains(key) ??
        false;
  }

  Future<void> markAnalyticsEventRecorded(
    String eventName,
    String stableId,
  ) async {
    final key = analyticsEventKey(eventName, stableId);
    final recorded = _prefs.getStringList(_keyRecordedAnalyticsEvents) ?? [];
    if (recorded.contains(key)) return;
    await _prefs.setStringList(
      _keyRecordedAnalyticsEvents,
      [...recorded, key],
    );
  }

  String analyticsEventKey(String eventName, String stableId) =>
      '$eventName:${sha256.convert(utf8.encode(stableId))}';

  String _pendingCreditPurchaseKey(String userId) =>
      '$_keyPendingCreditPurchasePrefix$userId';
}
