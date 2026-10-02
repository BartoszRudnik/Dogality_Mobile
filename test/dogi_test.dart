import 'dart:io';

import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/cubit/dogi_cubit.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi_message.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

void main() {
  test('nine semantic moods use supplied transparent poses', () {
    final paths = DogiMood.values.map((mood) => mood.assetPath).toSet();
    expect(paths.length, 7);
    for (final path in paths) {
      final decoded = image.decodePng(File(path).readAsBytesSync())!;
      expect(decoded.numChannels, 4);
      expect(decoded.getPixel(0, 0).a, 0);
    }
  });

  test('match reactions judge compatibility, never breed quality', () async {
    final cubit = DogiCubit()..showMatch(95);
    expect(cubit.state, DogiMood.matchFound);
    cubit.showMatch(80);
    expect(cubit.state, DogiMood.happy);
    cubit.showMatch(45);
    expect(cubit.state, DogiMood.curious);
    await cubit.close();
  });

  testWidgets('reduced motion is static, decorative and never blocks CTA', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: DogiMessage(
              mood: DogiMood.searching,
              screen: 'test',
              contextName: 'matching',
              message: 'Finding your match',
              actionLabel: 'Continue',
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final transform = tester.widget<Transform>(
      find
          .descendant(of: find.byType(Dogi), matching: find.byType(Transform))
          .first,
    );
    expect(transform.transform.getTranslation().y, 0);
    expect(find.byType(ExcludeSemantics), findsWidgets);
    await tester.tap(find.text('Continue'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sleeping remains static after a decorative tap', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Dogi(
            mood: DogiMood.sleeping,
            screen: 'test',
            contextName: 'empty',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Dogi));
    await tester.pump(const Duration(milliseconds: 450));
    final transform = tester.widget<Transform>(
      find
          .descendant(of: find.byType(Dogi), matching: find.byType(Transform))
          .first,
    );
    expect(transform.transform.getTranslation().y, 0);
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['en', 'es', 'fr', 'de', 'pl']) {
    for (final width in [320.0, 430.0]) {
      for (final brightness in Brightness.values) {
        testWidgets('Dogi fits $locale/$width/$brightness with large text', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(locale),
              theme: ThemeData(brightness: brightness),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (context) => Scaffold(
                  body: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: const TextScaler.linear(1.6),
                      disableAnimations: true,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: DogiMessage(
                        mood: DogiMood.curious,
                        screen: 'test',
                        contextName: 'welcome',
                        title: context.l10n.dogiHello,
                        message: context.l10n.dogiWelcome,
                        actionLabel: context.l10n.dogiSeeWhy,
                        onTap: () {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(Dogi), findsOneWidget);
        });
      }
    }
  }
}
