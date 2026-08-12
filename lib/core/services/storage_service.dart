import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyOnboardingSeen = 'onboarding_seen';
  static const String _keyRecentlyViewedBreedIds = 'recently_viewed_breed_ids';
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
}
