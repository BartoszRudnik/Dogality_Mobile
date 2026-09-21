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
  }
}

Map<String, dynamic> _readCatalog(File file) {
  return Map<String, dynamic>.from(jsonDecode(file.readAsStringSync()) as Map);
}
