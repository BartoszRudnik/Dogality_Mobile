import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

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
  Future<void> write(String key, dynamic value) async {
    values[key] = value;
  }
}

void main() {
  late _InMemoryStorage storage;

  setUp(() {
    storage = _InMemoryStorage();
    HydratedBloc.storage = storage;
  });

  tearDown(() async {
    await HydratedBloc.storage.close();
  });

  test('persists the selected app language for a new cubit instance', () async {
    final cubit = LocaleCubit()..selectLocale(AppLocale.polish);
    await Future<void>.delayed(Duration.zero);
    await cubit.close();

    final restored = LocaleCubit();

    expect(restored.state.selectedLocale, AppLocale.polish);
    await restored.close();
  });

  test(
    'falls back to English when Remote Config disables a selected language',
    () async {
      final cubit = LocaleCubit()
        ..selectLocale(AppLocale.french)
        ..updateEnabledLocales({AppLocale.english, AppLocale.polish});

      expect(cubit.state.selectedLocale, AppLocale.french);
      expect(cubit.state.effectiveSelectedLocale, AppLocale.english);
      expect(cubit.state.enabledLocales, {AppLocale.english, AppLocale.polish});

      cubit.updateEnabledLocales(AppLocale.values);
      expect(cubit.state.selectedLocale, AppLocale.french);
      expect(cubit.state.effectiveSelectedLocale, AppLocale.french);
      await cubit.close();
    },
  );

  test(
    'English remains available when a remote locale list omits it',
    () async {
      final cubit = LocaleCubit()..updateEnabledLocales({AppLocale.polish});

      expect(cubit.state.enabledLocales, {AppLocale.english, AppLocale.polish});
      await cubit.close();
    },
  );

  test(
    'round-trips a system-default preference without selecting a language',
    () async {
      final cubit = LocaleCubit();

      final json = cubit.toJson(cubit.state)!;
      final restoredState = cubit.fromJson(json)!;

      expect(restoredState.selectedLocale, isNull);
      expect(restoredState.enabledLocales, AppLocale.values.toSet());
      await cubit.close();
    },
  );
}
