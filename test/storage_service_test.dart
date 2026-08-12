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
}
