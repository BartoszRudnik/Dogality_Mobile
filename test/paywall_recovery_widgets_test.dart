import 'package:dogality/features/breed_report/presentation/widget/offerings_error_card.dart';
import 'package:dogality/features/breed_report/presentation/widget/pending_credit_confirmation_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('offers retry when StoreKit packages cannot be loaded', (
    tester,
  ) async {
    var retryCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OfferingsErrorCard(
            onRetry: () async => retryCount++,
          ),
        ),
      ),
    );

    expect(find.text('We could not load purchase options.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(retryCount, 1);
  });

  testWidgets('lets the user recheck a purchase persisted for later', (
    tester,
  ) async {
    var recheckCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PendingCreditConfirmationCard(
            onRecheck: () async => recheckCount++,
          ),
        ),
      ),
    );

    expect(find.text('Your purchase is being confirmed'), findsOneWidget);
    expect(
      find.textContaining('You can safely leave and come back'),
      findsOneWidget,
    );
    await tester.tap(find.text('Check credit confirmation'));
    await tester.pump();

    expect(recheckCount, 1);
  });
}
