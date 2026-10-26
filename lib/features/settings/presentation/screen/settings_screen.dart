import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/mail_launcher_service.dart';
import 'package:dogality/features/history/presentation/cubit/breeds_history_cubit.dart';
import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/settings/presentation/pages/changelog_page.dart';
import 'package:dogality/features/settings/presentation/widgets/profile_section.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_section_header.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_settings_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    final localeState = context.watch<LocaleCubit>().state;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.settings,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: DogalityContent(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SettingsPageSectionHeader(title: context.l10n.account),
            const ProfileSection(),
            SettingsPageSectionHeader(title: context.l10n.appearance),
            SettingsPageSettingsTile(
              icon: isDark ? Icons.dark_mode : Icons.light_mode,
              title: context.l10n.theme,
              subtitle: _getThemeName(context, themeMode),
              onTap: () => _showThemePicker(context),
            ),
            SettingsPageSettingsTile(
              icon: Icons.language_rounded,
              title: context.l10n.language,
              subtitle: _localeName(
                context,
                localeState.effectiveSelectedLocale,
                isSystemDefault: localeState.selectedLocale == null,
              ),
              onTap: () => _showLanguagePicker(context),
            ),
            const SizedBox(height: 24),
            SettingsPageSectionHeader(title: context.l10n.dataAndStorage),
            SettingsPageSettingsTile(
              icon: Icons.delete_outline,
              title: context.l10n.clearSearchHistory,
              subtitle: context.l10n.clearSearchHistorySubtitle,
              iconColor: AppColors.error,
              onTap: () => _showClearDataDialog(context),
            ),
            SettingsPageSettingsTile(
              icon: Icons.refresh,
              title: context.l10n.resetQuiz,
              subtitle: context.l10n.resetQuizSubtitle,
              onTap: () {
                context.read<QuizCubit>().resetQuiz();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.l10n.quizResetSuccessful,
                      style: const TextStyle(color: AppColors.textDarkPrimary),
                    ),
                    behavior: SnackBarBehavior.fixed,
                    backgroundColor: AppColors.secondary,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            SettingsPageSectionHeader(title: context.l10n.support),
            const SizedBox(height: 8),
            SettingsPageSettingsTile(
              icon: Icons.mail_outline,
              title: context.l10n.contactUs,
              subtitle: context.l10n.contactUsSubtitle,
              onTap: () => sl<MailLauncherService>().sendFeedback(context),
            ),
            SettingsPageSettingsTile(
              icon: Icons.feed_outlined,
              title: context.l10n.changelog,
              subtitle: context.l10n.changelogSubtitle,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => const ChangelogPage(),
                  settings: const RouteSettings(name: 'ChangelogPage'),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SettingsPageSectionHeader(title: context.l10n.about),
            SettingsPageSettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: context.l10n.privacyPolicy,
              onTap: () => _launchUrl(
                'https://bartoszrudnik.github.io/dogality/privacy_policy',
                context,
              ),
            ),
            SettingsPageSettingsTile(
              icon: Icons.description_outlined,
              title: context.l10n.termsOfService,
              onTap: () => _launchUrl(
                'https://bartoszrudnik.github.io/dogality/terms_of_service',
                context,
              ),
            ),
            FutureBuilder<PackageInfo>(
              future: _packageInfo,
              builder: (context, snapshot) => SettingsPageSettingsTile(
                icon: Icons.info_outline,
                title: context.l10n.version,
                subtitle: snapshot.hasData
                    ? '${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                    : null,
                trailing: const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeName(BuildContext context, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return context.l10n.systemDefault;
      case ThemeMode.light:
        return context.l10n.light;
      case ThemeMode.dark:
        return context.l10n.dark;
    }
  }

  Future<void> _showThemePicker(BuildContext context) async {
    final cubit = context.read<ThemeCubit>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sheetContext.l10n.theme,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (final mode in ThemeMode.values)
                _LanguageOption(
                  label: _getThemeName(sheetContext, mode),
                  isSelected: cubit.state == mode,
                  onTap: () {
                    cubit.updateTheme(mode);
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showClearDataDialog(BuildContext context) async {
    final l10n = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearAllDataTitle),
        content: Text(l10n.clearAllDataMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              final historyCubit = context.read<BreedsHistoryCubit>();
              final quizSessionHistoryCubit = context
                  .read<QuizSessionHistoryCubit>();
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              await historyCubit.clearAll();
              await quizSessionHistoryCubit.clearAll();

              if (!context.mounted) return;
              navigator.pop();
              scaffoldMessenger.showSnackBar(
                SnackBar(
                  content: Text(
                    l10n.dataCleared,
                    style: const TextStyle(color: AppColors.textDarkPrimary),
                  ),
                  behavior: SnackBarBehavior.fixed,
                  backgroundColor: AppColors.secondary,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url, BuildContext context) async {
    final uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } on Exception catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.couldNotLaunchUrl,
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.fixed,
            action: SnackBarAction(
              label: context.l10n.commonOk,
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    }
  }

  Future<void> _showLanguagePicker(BuildContext context) async {
    final cubit = context.read<LocaleCubit>();

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => BlocProvider.value(
        value: cubit,
        child: LanguagePickerSheet(
          onSelected: (locale) async {
            final previousLocale = cubit.contentLanguageCode;
            if (locale == null) {
              cubit.selectSystemDefault();
            } else {
              cubit.selectLocale(locale);
            }

            sl<AnalyticsService>()
                .logLanguageChanged(
                  previousLocale: previousLocale,
                  selectedLocale: locale?.languageCode ?? 'system',
                  resolvedLocale: cubit.contentLanguageCode,
                  isSystemDefault: locale == null,
                )
                .ignore();
            if (sheetContext.mounted) Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
  }

  String _localeName(
    BuildContext context,
    AppLocale? locale, {
    required bool isSystemDefault,
  }) {
    if (isSystemDefault) return context.l10n.systemDefault;
    return _languageName(context, locale!);
  }

  static String _languageName(BuildContext context, AppLocale locale) {
    return switch (locale) {
      AppLocale.english => context.l10n.english,
      AppLocale.spanish => context.l10n.spanish,
      AppLocale.french => context.l10n.french,
      AppLocale.german => context.l10n.german,
      AppLocale.polish => context.l10n.polish,
    };
  }
}

class LanguagePickerSheet extends StatelessWidget {
  const LanguagePickerSheet({required this.onSelected, super.key});

  final ValueChanged<AppLocale?> onSelected;

  @override
  Widget build(BuildContext context) {
    final localeState = context.watch<LocaleCubit>().state;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.selectLanguage,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.languageSelectionHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _LanguageOption(
            label: context.l10n.systemDefault,
            isSelected: localeState.selectedLocale == null,
            onTap: () => onSelected(null),
          ),
          for (final locale in AppLocale.values)
            if (localeState.enabledLocales.contains(locale))
              _LanguageOption(
                label: SettingsScreen._languageName(context, locale),
                isSelected: localeState.effectiveSelectedLocale == locale,
                onTap: () => onSelected(locale),
              ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    minVerticalPadding: 8,
    onTap: onTap,
    leading: Icon(
      isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
      color: isSelected ? Theme.of(context).colorScheme.primary : null,
    ),
    title: Text(label),
  );
}
