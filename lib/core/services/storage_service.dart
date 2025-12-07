import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyOnboardingSeen = 'onboarding_seen';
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
}
