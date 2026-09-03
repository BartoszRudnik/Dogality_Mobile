import 'dart:io';

import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

class UpdateService {
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  Future<void> init() async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: const Duration(hours: 1),
      ),
    );

    await _remoteConfig.setDefaults({
      'min_version_android': '0.0.0',
      'min_version_ios': '0.0.0',
      'adoption_enabled': false,
      'enabled_app_locales': 'en,es,fr,de,pl',
    });
  }

  bool get isAdoptionEnabled => _remoteConfig.getBool('adoption_enabled');

  /// Returns a safe subset of shipped locales. Invalid Remote Config values
  /// fall back to every shipped locale, so a configuration mistake never hides
  /// all language choices from users.
  Set<AppLocale> get enabledAppLocales {
    final configured = _remoteConfig
        .getString('enabled_app_locales')
        .split(',')
        .map(AppLocale.fromLanguageCode)
        .whereType<AppLocale>()
        .toSet();

    return configured.isEmpty ? AppLocale.values.toSet() : configured;
  }

  Future<bool> isUpdateRequired() async {
    try {
      await _remoteConfig.fetchAndActivate();

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = Version.parse(packageInfo.version);

      String minVersionString;
      if (Platform.isAndroid) {
        minVersionString = _remoteConfig.getString('min_version_android');
      } else if (Platform.isIOS) {
        minVersionString = _remoteConfig.getString('min_version_ios');
      } else {
        return false;
      }

      if (minVersionString.isEmpty) return false;

      final minVersion = Version.parse(minVersionString);

      return currentVersion < minVersion;
    } on Exception catch (_) {
      return false;
    }
  }
}
