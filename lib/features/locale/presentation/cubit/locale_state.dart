part of 'locale_cubit.dart';

class LocaleState extends Equatable {
  const LocaleState({
    required this.selectedLocale,
    required this.enabledLocales,
  });

  factory LocaleState.initial() => LocaleState(
    selectedLocale: null,
    enabledLocales: AppLocale.values.toSet(),
  );

  /// Null means follow the device locale. MaterialApp resolves unsupported
  /// device languages to English via its localeResolutionCallback.
  final AppLocale? selectedLocale;
  final Set<AppLocale> enabledLocales;

  /// Keep the saved preference when a locale is temporarily disabled, while
  /// displaying English until it is available again.
  AppLocale? get effectiveSelectedLocale {
    final selected = selectedLocale;
    if (selected == null) return null;
    return enabledLocales.contains(selected) ? selected : AppLocale.fallback;
  }

  LocaleState copyWith({
    AppLocale? selectedLocale,
    Set<AppLocale>? enabledLocales,
    bool clearSelectedLocale = false,
  }) {
    return LocaleState(
      selectedLocale: clearSelectedLocale
          ? null
          : selectedLocale ?? this.selectedLocale,
      enabledLocales: enabledLocales ?? this.enabledLocales,
    );
  }

  @override
  List<Object?> get props => [selectedLocale, enabledLocales];
}
