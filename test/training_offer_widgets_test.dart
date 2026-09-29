import 'dart:convert';
import 'dart:io';

import 'package:dogality/features/dog_training/data/models/training_plan_model.dart';
import 'package:dogality/features/dog_training/presentation/widget/todays_training_card.dart';
import 'package:dogality/features/dog_training/presentation/widget/training_plan_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(
  Widget child, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: SingleChildScrollView(child: Center(child: child)),
    ),
  ),
);

void main() {
  late Map<String, TrainingPlanModel> plans;

  setUpAll(() async {
    final decoded =
        jsonDecode(
              await File('assets/json/training_plans.json').readAsString(),
            )
            as Map<String, dynamic>;
    plans = {
      for (final source
          in (decoded['plans'] as List<dynamic>).cast<Map<String, dynamic>>())
        source['id'] as String: TrainingPlanModel.fromJson(source),
    };
  });

  testWidgets('today card shows actual day, progress and next goal', (
    tester,
  ) async {
    final plan = plans['leash_pulling_basic']!;
    await tester.pumpWidget(
      _app(
        TodaysTrainingCard(
          plan: plan,
          isCompleted: false,
          hasPremiumAccess: false,
          completedDays: 3,
          sessionTitle: plan.sessions[3].title,
          day: 4,
          onTap: () {},
          onLockedTap: () {},
        ),
      ),
    );

    expect(find.textContaining('Day 4 of 7'), findsOneWidget);
    expect(find.text('3/7 sessions completed'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(3 / 7, 0.001),
    );
  });

  testWidgets('locked seven-day path previews value without exposing steps', (
    tester,
  ) async {
    final plan = plans['calm_greetings']!;
    var lockedTaps = 0;
    await tester.pumpWidget(
      _app(
        TrainingPlanCard(
          plan: plan,
          completedSessionIds: const [],
          hasPremiumAccess: false,
          onTap: () {},
          onLockedTap: () => lockedTaps++,
        ),
      ),
    );

    expect(find.text('7-day routine preview'), findsOneWidget);
    expect(find.text('Next goal: Four Paws on the Floor'), findsOneWidget);
    expect(find.textContaining(plan.sessions.first.steps.first), findsNothing);
    await tester.tap(find.text(plan.title));
    expect(lockedTaps, 1);
  });

  testWidgets('short Premium module is honestly labelled three days', (
    tester,
  ) async {
    final plan = plans['separation_anxiety_intro']!;
    await tester.pumpWidget(
      _app(
        TrainingPlanCard(
          plan: plan,
          completedSessionIds: const [],
          hasPremiumAccess: false,
          onTap: () {},
          onLockedTap: () {},
        ),
      ),
    );

    expect(find.text('3-day routine preview'), findsOneWidget);
    expect(find.text('Next goal: Short Departures'), findsOneWidget);
  });

  testWidgets('unlocked short module keeps an honest duration and progress', (
    tester,
  ) async {
    final plan = plans['separation_anxiety_intro']!;
    await tester.pumpWidget(
      _app(
        TrainingPlanCard(
          plan: plan,
          completedSessionIds: const ['separation_001'],
          hasPremiumAccess: true,
          onTap: () {},
          onLockedTap: () {},
        ),
      ),
    );
    expect(find.text('3-day routine'), findsOneWidget);
    expect(find.text('1/3 sessions completed'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        TrainingPlanCard(
          plan: plan,
          completedSessionIds: const ['separation_001'],
          hasPremiumAccess: false,
          onTap: () {},
          onLockedTap: () {},
        ),
      ),
    );
    expect(find.text('1/3 sessions completed'), findsOneWidget);
  });

  for (final locale in const ['de', 'es', 'fr', 'pl']) {
    testWidgets('locked offer fits a narrow screen in $locale', (tester) async {
      final plan = plans['calm_greetings']!;
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 288,
            child: TodaysTrainingCard(
              plan: plan,
              isCompleted: false,
              hasPremiumAccess: false,
              completedDays: 0,
              sessionTitle: plan.sessions.first.title,
              day: 1,
              onTap: () {},
              onLockedTap: () {},
            ),
          ),
          locale: Locale(locale),
          textScale: 1.4,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
