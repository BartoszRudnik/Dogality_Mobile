import 'package:flutter/material.dart';

/// The locales that Dogality ships with. Keep this list aligned with the ARB
/// catalogues and the server-side report locale allow-list.
enum AppLocale {
  english('en'),
  spanish('es'),
  french('fr'),
  german('de'),
  polish('pl');

  const AppLocale(this.languageCode);

  final String languageCode;

  Locale get locale => Locale(languageCode);

  static const AppLocale fallback = AppLocale.english;

  static AppLocale? fromLanguageCode(String? code) {
    if (code == null) return null;

    final normalized = code.trim().toLowerCase().split(RegExp('[-_]')).first;
    for (final locale in values) {
      if (locale.languageCode == normalized) return locale;
    }
    return null;
  }
}
