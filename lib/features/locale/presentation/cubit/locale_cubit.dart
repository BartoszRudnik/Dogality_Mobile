import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

part 'locale_state.dart';

/// Persists only the user's preference. Remote Config can hide a locale at any
/// time, but a malformed or unavailable config can never leave the app without
/// a supported language.
class LocaleCubit extends HydratedCubit<LocaleState> {
  LocaleCubit() : super(LocaleState.initial());

  void selectSystemDefault() => emit(state.copyWith(clearSelectedLocale: true));

  void selectLocale(AppLocale locale) {
    if (!state.enabledLocales.contains(locale)) return;
    emit(state.copyWith(selectedLocale: locale));
  }

  void updateEnabledLocales(Iterable<AppLocale> locales) {
    final configured = locales.toSet();
    final enabled = configured.isEmpty ? AppLocale.values.toSet() : configured;
    final selected = state.selectedLocale;

    emit(
      state.copyWith(
        enabledLocales: enabled,
        selectedLocale: selected != null && !enabled.contains(selected)
            ? AppLocale.fallback
            : selected,
      ),
    );
  }

  @override
  LocaleState? fromJson(Map<String, dynamic> json) {
    return LocaleState(
      selectedLocale: AppLocale.fromLanguageCode(
        json['selected_locale'] as String?,
      ),
      enabledLocales: AppLocale.values.toSet(),
    );
  }

  @override
  Map<String, dynamic>? toJson(LocaleState state) {
    return {'selected_locale': state.selectedLocale?.languageCode};
  }
}
