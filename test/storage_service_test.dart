import 'package:dogality/core/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('keeps recently viewed breeds unique and most recent first', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();

    for (var index = 0; index < 7; index++) {
      await storage.addRecentlyViewedBreed('breed_$index');
    }
    await storage.addRecentlyViewedBreed('breed_3');

    expect(
      storage.recentlyViewedBreedIds,
      ['breed_3', 'breed_6', 'breed_5', 'breed_4', 'breed_2', 'breed_1'],
    );
  });

  test('restores and clears a pending credit purchase for its owner', () async {
    SharedPreferences.setMockInitialValues({});
    final firstStorage = StorageService();
    await firstStorage.init();

    final purchase = PendingCreditPurchase(
      userId: 'user_a',
      packageId: 'com.rudnik.dogality.decision',
      previousCredits: 2,
      analyticsSource: 'quiz_results',
      purchasedAt: DateTime.utc(2026, 8, 27, 10),
      reportType: 'comparison',
      transactionId: 'store-transaction-1',
    );
    await firstStorage.savePendingCreditPurchase(purchase);

    final restartedStorage = StorageService();
    await restartedStorage.init();

    final restored = restartedStorage.pendingCreditPurchaseForUser('user_a');
    expect(restored, isNotNull);
    expect(restored!.packageId, purchase.packageId);
    expect(restored.previousCredits, 2);
    expect(restored.analyticsSource, 'quiz_results');
    expect(restored.reportType, 'comparison');
    expect(restored.transactionId, 'store-transaction-1');
    expect(
      restartedStorage.pendingCreditPurchaseForUser('user_b'),
      isNull,
    );

    await restartedStorage.savePendingCreditPurchase(
      PendingCreditPurchase(
        userId: 'user_b',
        packageId: 'com.rudnik.dogality.starter',
        previousCredits: 0,
        analyticsSource: 'breed_details',
        purchasedAt: DateTime.utc(2026, 8, 27, 11),
      ),
    );
    expect(
      restartedStorage.pendingCreditPurchaseForUser('user_a'),
      isNotNull,
    );

    await restartedStorage.clearPendingCreditPurchase(userId: 'user_b');
    expect(
      restartedStorage.pendingCreditPurchaseForUser('user_a'),
      isNotNull,
    );

    await restartedStorage.clearPendingCreditPurchase(userId: 'user_a');
    expect(
      restartedStorage.pendingCreditPurchaseForUser('user_a'),
      isNull,
    );
  });

  test('legacy pending purchases remain readable', () {
    final purchase = PendingCreditPurchase.fromJson({
      'userId': 'user_a',
      'packageId': 'com.rudnik.dogality.starter',
      'previousCredits': 0,
      'analyticsSource': 'comparison_report',
      'purchasedAt': '2026-08-27T10:00:00.000Z',
    });

    expect(purchase.reportType, 'comparison');
    expect(purchase.transactionId, isNull);
  });
}
