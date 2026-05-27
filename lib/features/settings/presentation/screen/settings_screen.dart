import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/mail_launcher_service.dart';
import 'package:dogality/features/history/presentation/cubit/breeds_history_cubit.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/quiz_session_history/presentation/cubit/quiz_session_history_cubit.dart';
import 'package:dogality/features/settings/presentation/pages/changelog_page.dart';
import 'package:dogality/features/settings/presentation/widgets/profile_section.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_section_header.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_settings_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SettingsPageSectionHeader(title: 'Account'),
          const ProfileSection(),
          const SettingsPageSectionHeader(title: 'Appearance'),
          SettingsPageSettingsTile(
            icon: isDark ? Icons.dark_mode : Icons.light_mode,
            title: 'Theme',
            subtitle: _getThemeName(themeCubit.state),
            trailing: DropdownButton<ThemeMode>(
              value: themeCubit.state,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text('System'),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text('Light'),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text('Dark'),
                ),
              ],
              onChanged: (val) {
                if (val != null) themeCubit.updateTheme(val);
              },
            ),
          ),
          const SizedBox(height: 24),
          const SettingsPageSectionHeader(title: 'Data & Storage'),
          SettingsPageSettingsTile(
            icon: Icons.delete_outline,
            title: 'Clear Search History',
            subtitle: 'Remove all saved breeds and quiz results',
            iconColor: AppColors.error,
            onTap: () => _showClearDataDialog(context),
          ),
          SettingsPageSettingsTile(
            icon: Icons.refresh,
            title: 'Reset Quiz',
            subtitle: 'Clear current quiz progress',
            onTap: () {
              context.read<QuizCubit>().resetQuiz();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Quiz reset successful',
                    style: TextStyle(color: AppColors.textDarkPrimary),
                  ),
                  behavior: SnackBarBehavior.fixed,
                  backgroundColor: AppColors.secondary,
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const SettingsPageSectionHeader(title: 'Support'),
          const SizedBox(height: 8),
          SettingsPageSettingsTile(
            icon: Icons.mail_outline,
            title: 'Contact us',
            subtitle: 'Send feedback or report bugs',
            onTap: () => sl<MailLauncherService>().sendFeedback(context),
          ),
          SettingsPageSettingsTile(
            icon: Icons.feed_outlined,
            title: 'Changelog',
            subtitle: "See what's new in Dogality",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const ChangelogPage(),
                settings: const RouteSettings(name: 'ChangelogPage'),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SettingsPageSectionHeader(title: 'About'),
          SettingsPageSettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => _launchUrl('https://bartoszrudnik.github.io/dogality/privacy_policy', context),
          ),
          SettingsPageSettingsTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () => _launchUrl('https://bartoszrudnik.github.io/dogality/terms_of_service', context),
          ),
          const SettingsPageSettingsTile(
            icon: Icons.info_outline,
            title: 'Version',
            subtitle: '1.0.0 (Build 1)',
            trailing: SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System Default';
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
    }
  }

  Future<void> _showClearDataDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This will permanently delete all your saved breeds and quiz results. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final historyCubit = context.read<BreedsHistoryCubit>();
              final quizSessionHistoryCubit = context.read<QuizSessionHistoryCubit>();
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              await historyCubit.clearAll();
              await quizSessionHistoryCubit.clearAll();

              navigator.pop();
              scaffoldMessenger.showSnackBar(
                const SnackBar(
                  content: Text(
                    'Data cleared',
                    style: TextStyle(color: AppColors.textDarkPrimary),
                  ),
                  behavior: SnackBarBehavior.fixed,
                  backgroundColor: AppColors.secondary,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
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
              'Could not launch $url',
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.fixed,
            action: SnackBarAction(
              label: 'OK',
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
}
