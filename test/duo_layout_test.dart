import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/home/presentation/widgets/adaptive_navigation_scaffold.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'navigation changes at 600 without disposing the active subtree',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 700);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final lifecycle = <String>[];
      final selected = ValueNotifier(0);
      addTearDown(selected.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ValueListenableBuilder(
            valueListenable: selected,
            builder: (_, index, _) => AdaptiveNavigationScaffold(
              selectedIndex: index,
              onDestinationSelected: (value) => selected.value = value,
              body: _SessionProbe(lifecycle: lifecycle),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Milo');
      for (final width in [599.0, 600.0, 840.0, 599.0, 390.0]) {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpAndSettle();
        expect(
          find.byType(NavigationRail),
          width >= 600 ? findsOneWidget : findsNothing,
        );
        expect(find.text('Milo'), findsOneWidget);
        expect(lifecycle, ['init']);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('navigation keeps content inside horizontal safe margins', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(left: 44, right: 34);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetPadding);
    const contentKey = ValueKey('safe-content');
    Size? reportedSize;
    for (final width in [840.0, 390.0, 840.0]) {
      tester.view.physicalSize = Size(width, 390);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AdaptiveNavigationScaffold(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: Builder(
              builder: (context) {
                reportedSize = MediaQuery.sizeOf(context);
                return const SizedBox.expand(key: contentKey);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final content = tester.getRect(find.byKey(contentKey));
      expect(content.left, 44);
      expect(content.right, lessThanOrEqualTo(width - 34));
      expect(content.width, width - 78 - (width >= 600 ? 96 : 0));
      expect(reportedSize!.width, content.width);
      expect(tester.takeException(), isNull);
    }
  });

  for (final language in ['pl', 'en', 'de', 'es', 'fr']) {
    testWidgets(
      'navigation, natural card heights and reading width: $language',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (final brightness in Brightness.values) {
          for (final scale in [1.0, 2.0]) {
            for (final size in [
              const Size(320, 568),
              const Size(390, 700),
              const Size(599, 320),
              const Size(600, 320),
              const Size(840, 390),
              const Size(669, 951),
              const Size(951, 669),
            ]) {
              tester.view.physicalSize = size;
              await tester.pumpWidget(
                MaterialApp(
                  locale: Locale(language),
                  theme: ThemeData(brightness: brightness),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: AdaptiveNavigationScaffold(
                    selectedIndex: 3,
                    onDestinationSelected: (_) {},
                    body: AdaptiveCardList(
                      itemCount: 7,
                      itemBuilder: (_, index) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            List.filled(
                              index + 1,
                              'Dogality $language',
                            ).join(' '),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: '$language $brightness $scale $size',
              );
            }
          }
        }
      },
    );
  }
}

class _SessionProbe extends StatefulWidget {
  const _SessionProbe({required this.lifecycle});
  final List<String> lifecycle;
  @override
  State<_SessionProbe> createState() => _SessionProbeState();
}

class _SessionProbeState extends State<_SessionProbe> {
  final controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    widget.lifecycle.add('init');
  }

  @override
  void dispose() {
    widget.lifecycle.add('dispose');
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(controller: controller);
}
