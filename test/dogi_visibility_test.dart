import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Analytics extends Mock implements AnalyticsService {}

void main() {
  late _Analytics analytics;
  setUp(() {
    analytics = _Analytics();
    when(
      () => analytics.logMascotImpression(
        screen: any(named: 'screen'),
        state: any(named: 'state'),
        contextName: any(named: 'contextName'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => analytics.logMascotJourney(
        event: any(named: 'event'),
        source: any(named: 'source'),
      ),
    ).thenAnswer((_) async {});
    sl.registerSingleton<AnalyticsService>(analytics);
  });
  tearDown(() => sl.unregister<AnalyticsService>());

  testWidgets('hidden tab does not animate or record an impression', (
    tester,
  ) async {
    final visible = ValueNotifier(false);
    addTearDown(visible.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: visible,
            builder: (_, active, _) => TickerMode(
              enabled: active,
              child: const Dogi(
                mood: DogiMood.searching,
                screen: 'test',
                contextName: 'matching',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    verifyNever(
      () => analytics.logMascotImpression(
        screen: any(named: 'screen'),
        state: any(named: 'state'),
        contextName: any(named: 'contextName'),
      ),
    );
    visible.value = true;
    await tester.pump();
    await tester.pump();
    verify(
      () => analytics.logMascotImpression(
        screen: 'test',
        state: 'searching',
        contextName: 'matching',
      ),
    ).called(1);
    visible.value = false;
    await tester.pump();
    await tester.pumpAndSettle();
  });

  testWidgets('mascot impression waits until mascot is actually visible', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            child: const Column(
              children: [
                SizedBox(height: 1000),
                Dogi(
                  mood: DogiMood.happy,
                  screen: 'test',
                  contextName: 'premium_discovery',
                ),
                SizedBox(height: 500),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    verifyNever(
      () => analytics.logMascotImpression(
        screen: 'test',
        state: 'happy',
        contextName: 'premium_discovery',
      ),
    );
    scroll.jumpTo(800);
    await tester.pump();
    await tester.pump();
    verify(
      () => analytics.logMascotImpression(
        screen: 'test',
        state: 'happy',
        contextName: 'premium_discovery',
      ),
    ).called(1);
    scroll.jumpTo(0);
    await tester.pump();
    scroll.jumpTo(800);
    await tester.pump();
    verifyNever(
      () => analytics.logMascotImpression(
        screen: 'test',
        state: 'happy',
        contextName: 'premium_discovery',
      ),
    );
  });
}
