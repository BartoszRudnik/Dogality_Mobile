import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:dogality/features/family_quiz/presentation/widgets/family_quiz_conflict_tile.dart';
import 'package:dogality/features/results/presentation/utils/localized_match_explanation.dart';
import 'package:dogality/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const question = <String, dynamic>{
    'title': 'Jaki jest miesięczny budżet?',
    'options': [
      {'value': 1, 'label': 'Oszczędny'},
      {'value': 5, 'label': 'Elastyczny'},
    ],
  };

  testWidgets('current result uses localized choices, not saved English copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FamilyQuizConflictTile(
            conflict: FamilyQuizConflict(
              code: 'budget',
              title: 'Budget expectations differ',
              description: 'Legacy English description',
              severity: FamilyQuizConflictSeverity.high,
              valueCodes: ['1', '5'],
            ),
            question: question,
          ),
        ),
      ),
    );

    expect(find.text('Jaki jest miesięczny budżet?'), findsOneWidget);
    expect(find.textContaining('Oszczędny · Elastyczny'), findsOneWidget);
    expect(find.textContaining('Legacy English'), findsNothing);
  });

  testWidgets('legacy result without codes uses a translated fallback', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FamilyQuizConflictTile(
            conflict: FamilyQuizConflict(
              code: 'budget',
              title: 'Budget expectations differ',
              description: 'Legacy English description',
              severity: FamilyQuizConflictSeverity.high,
            ),
            question: question,
          ),
        ),
      ),
    );

    expect(find.textContaining('wybrali różne opcje'), findsOneWidget);
    expect(find.textContaining('Legacy English'), findsNothing);
  });

  testWidgets('family-specific explanations are localized', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => Text(
              localizeMatchExplanation(
                context,
                'Barking tolerance mismatch',
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.textContaining('Może szczekać'), findsOneWidget);
  });
}
