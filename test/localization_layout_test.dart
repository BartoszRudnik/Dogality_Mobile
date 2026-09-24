import 'package:dogality/features/home/presentation/widgets/dogality_bottom_navigation.dart';
import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/settings/presentation/screen/settings_screen.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_settings_tile.dart';
import 'package:dogality/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

void main() {
  setUp(() => HydratedBloc.storage = _InMemoryStorage());

  testWidgets('language sheet scrolls to every option on a short phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = LocaleCubit();
    addTearDown(cubit.close);
    AppLocale? selected;

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  useSafeArea: true,
                  isScrollControlled: true,
                  builder: (sheetContext) => BlocProvider.value(
                    value: cubit,
                    child: LanguagePickerSheet(
                      onSelected: (locale) {
                        selected = locale;
                        Navigator.pop(sheetContext);
                      },
                    ),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Polaco'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Polaco'));
    await tester.pumpAndSettle();

    expect(selected, AppLocale.polish);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme row keeps title readable with a long Spanish value', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SettingsPageSettingsTile(
            icon: Icons.light_mode,
            title: 'Motyw',
            subtitle: 'Predeterminado del sistema',
          ),
        ),
      ),
    );

    expect(find.text('Motyw'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom navigation fits all languages and accessible text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final language in const ['en', 'es', 'fr', 'de', 'pl']) {
      for (final width in const [320.0, 375.0, 430.0]) {
        for (final scale in const [1.0, 1.3, 1.6]) {
          tester.view.physicalSize = Size(width, 568);
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 568),
                  textScaler: TextScaler.linear(scale),
                ),
                child: Scaffold(
                  bottomNavigationBar: DogalityBottomNavigation(
                    selectedIndex: 3,
                    onDestinationSelected: (_) {},
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: '$language at $width px and ${scale}x text',
          );
        }
      }
    }
  });
}

class _InMemoryStorage implements Storage {
  final values = <String, dynamic>{};

  @override
  Future<void> clear() async => values.clear();

  @override
  Future<void> close() async {}

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  dynamic read(String key) => values[key];

  @override
  Future<void> write(String key, dynamic value) async => values[key] = value;
}
