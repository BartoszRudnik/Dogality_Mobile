import 'package:dogality/features/breed_report/presentation/widget/benefit_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('wraps long benefit text within a narrow paywall', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const benefit = 'Side-by-side energy, training and home needs';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BenefitRow(text: benefit),
        ),
      ),
    );

    expect(find.text(benefit), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
