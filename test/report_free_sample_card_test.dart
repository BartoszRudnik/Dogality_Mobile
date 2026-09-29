import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:dogality/features/results/domain/entities/match_result.dart';
import 'package:dogality/features/results/presentation/widgets/report_free_sample_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _match = MatchResult(
  breed: const Breed(
    id: 'maltese',
    name: 'Maltese',
    apiBreedKey: 'maltese',
    specs: BreedSpecs(
      energyLevel: 3,
      size: 1,
      trainability: 4,
      barkingLevel: 3,
      groomingNeeds: 5,
      coldTolerance: 3,
      heatTolerance: 3,
      kidsFriendly: 3,
      independenceLevel: 2,
      protectiveness: 2,
    ),
    description: '',
    tags: [],
    imageUrlEndpoint: '',
  ),
  matchPercentage: 86,
  warnings: ['High grooming needs'],
);

void main() {
  for (final locale in const ['en', 'es', 'fr', 'de', 'pl']) {
    testWidgets(
      'free report sample stays readable on a narrow phone: $locale',
      (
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
            home: Scaffold(
              body: MediaQuery(
                data: const MediaQueryData(
                  textScaler: TextScaler.linear(1.5),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ReportFreeSampleCard(
                    match: _match,
                    userAnswers: const {'grooming': 1},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ReportFreeSampleCard), findsOneWidget);
        expect(find.textContaining('Maltese'), findsOneWidget);
        expect(find.textContaining('5/5'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byType(ReportFreeSampleCard)).width,
          lessThanOrEqualTo(320),
        );
      },
    );
  }
}
