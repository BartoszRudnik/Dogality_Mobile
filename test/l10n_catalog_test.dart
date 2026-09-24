import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalogDirectory = Directory('lib/l10n');
  final template = _readCatalog(File('${catalogDirectory.path}/app_en.arb'));
  final templateKeys = template.keys
      .where((key) => !key.startsWith('@'))
      .toSet();

  for (final languageCode in ['es', 'fr', 'de', 'pl']) {
    test('$languageCode ARB contains every English message with a value', () {
      final catalog = _readCatalog(
        File('${catalogDirectory.path}/app_$languageCode.arb'),
      );
      final translatedKeys = catalog.keys
          .where((key) => !key.startsWith('@'))
          .toSet();

      expect(translatedKeys, templateKeys);
      for (final key in templateKeys) {
        expect(catalog[key], isA<String>(), reason: '$languageCode:$key');
        expect(
          (catalog[key] as String).trim(),
          isNotEmpty,
          reason: '$languageCode:$key',
        );
      }

      final intentionalSharedCopy = {
        'appName',
        'version',
        // Dogopedia is the product's proper name on the Explore screen.
        'exploreTitle',
        // "Quiz" is the established short navigation label in these locales.
        if (languageCode != 'pl') 'navQuiz',
        if (languageCode == 'de') 'resultsMatch',
      };
      for (final key in templateKeys.difference(intentionalSharedCopy)) {
        expect(
          catalog[key],
          isNot(template[key]),
          reason:
              '$languageCode:$key unexpectedly matches the English catalog; '
              'add a translation or explicitly document intentionally shared copy.',
        );
      }
    });

    test('$languageCode changelog keeps every release in order', () {
      final english = File('assets/changelog/CHANGELOG.md').readAsStringSync();
      final localized = File(
        'assets/changelog/CHANGELOG_$languageCode.md',
      ).readAsStringSync();
      final versionPattern = RegExp(r'^## v\d+\.\d+\.\d+$', multiLine: true);

      expect(
        versionPattern.allMatches(localized).map((match) => match.group(0)),
        versionPattern.allMatches(english).map((match) => match.group(0)),
      );
      expect(localized, isNot(english));
    });
  }
}

Map<String, dynamic> _readCatalog(File file) {
  return Map<String, dynamic>.from(jsonDecode(file.readAsStringSync()) as Map);
}
