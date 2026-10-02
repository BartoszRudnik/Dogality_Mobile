import 'package:dogality/core/presentation/widgets/visible_once.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('offer exposure follows its CTA, not artwork above it', (
    tester,
  ) async {
    final scroll = ScrollController();
    final active = ValueNotifier(false);
    addTearDown(scroll.dispose);
    addTearDown(active.dispose);
    var impressions = 0;
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: active,
            builder: (_, enabled, _) => TickerMode(
              enabled: enabled,
              child: SingleChildScrollView(
                controller: scroll,
                child: Column(
                  children: [
                    const SizedBox(height: 900),
                    const Text('Mascot introduction'),
                    const SizedBox(height: 500),
                    VisibleOnce(
                      onVisible: () => impressions++,
                      child: FilledButton(
                        onPressed: () => taps++,
                        child: const Text('Unlock next plan'),
                      ),
                    ),
                    const SizedBox(height: 600),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(impressions, 0);
    scroll.jumpTo(650);
    active.value = true;
    await tester.pump();
    await tester.pump();
    expect(impressions, 0);
    active.value = false;
    scroll.jumpTo(1200);
    await tester.pump();
    await tester.pump();
    expect(impressions, 0);
    active.value = true;
    await tester.pump();
    await tester.pump();
    expect(impressions, 1);
    await tester.tap(find.text('Unlock next plan'));
    expect(taps, 1);
    scroll.jumpTo(0);
    await tester.pump();
    scroll.jumpTo(1200);
    await tester.pump();
    expect(impressions, 1);
    expect(tester.takeException(), isNull);
  });
}
