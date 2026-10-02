import 'dart:convert';
import 'dart:io';

import 'package:dogality/features/mascot/presentation/widgets/dogi_match_explanation.dart';
import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final breeds =
      jsonDecode(File('assets/json/breeds_data.json').readAsStringSync())
          as List<dynamic>;
  final match = MatchResult(
    breed: BreedModel.fromJson(breeds.first as Map<String, dynamic>),
    matchPercentage: 82,
    matchReasons: const ['Perfect energy match', 'Beginner friendly'],
    warnings: const ['High grooming needs'],
  );
  for (final locale in ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets('free evidence sheet is readable and dismissible in $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.6),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => DogiMatchExplanation(match: match),
                ),
                child: const Text('Explain'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Explain'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(3));
      expect(find.text(match.breed.name), findsOneWidget);
      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(DogiMatchExplanation));
      final label = MaterialLocalizations.of(context).closeButtonLabel;
      await tester.scrollUntilVisible(
        find.text(label),
        100,
        scrollable: find.descendant(
          of: find.byType(DogiMatchExplanation),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.byType(DogiMatchExplanation), findsNothing);
    });
  }
}
