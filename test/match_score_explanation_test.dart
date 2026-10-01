import 'package:dogality/features/results/presentation/widgets/match_score_explanation.dart';
import 'package:dogality/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('explains score and ties in every locale on a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final language in const ['en', 'es', 'fr', 'de', 'pl']) {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: MatchScoreExplanation(hasTopScoreTie: true),
              ),
            ),
          ),
        ),
      );

      final copy = lookupAppLocalizations(Locale(language));
      expect(find.text(copy.resultsScoreExplanation), findsOneWidget);
      expect(find.text(copy.resultsTiedScoreExplanation), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
