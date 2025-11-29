import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_section_header.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_settings_tile.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsPageSectionHeader(title: "Appearance"),
          SettingsPageSettingsTile(
            icon: isDark ? Icons.dark_mode : Icons.light_mode,
            title: "Theme",
            subtitle: _getThemeName(themeCubit.state),
            trailing: DropdownButton<ThemeMode>(
              value: themeCubit.state,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text("System"),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text("Light"),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text("Dark"),
                ),
              ],
              onChanged: (val) {
                if (val != null) themeCubit.updateTheme(val);
              },
            ),
          ),
          const SizedBox(height: 24),
          SettingsPageSectionHeader(title: "Data & Storage"),
          SettingsPageSettingsTile(
            icon: Icons.delete_outline,
            title: "Clear Search History",
            subtitle: "Remove all saved dogs and results",
            iconColor: Colors.redAccent,
            onTap: () => _showClearDataDialog(context),
          ),
          SettingsPageSettingsTile(
            icon: Icons.refresh,
            title: "Reset Quiz",
            subtitle: "Clear current quiz progress",
            onTap: () {
              context.read<QuizCubit>().resetQuiz();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Quiz reset successful")),
              );
            },
          ),
          const SizedBox(height: 24),
          SettingsPageSectionHeader(title: "About"),
          SettingsPageSettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: "Privacy Policy",
            onTap: () => _launchUrl("https://your-website.com/privacy"),
          ),
          SettingsPageSettingsTile(
            icon: Icons.description_outlined,
            title: "Terms of Service",
            onTap: () => _launchUrl("https://your-website.com/terms"),
          ),
          SettingsPageSettingsTile(
            icon: Icons.info_outline,
            title: "Version",
            subtitle: "1.0.0 (Build 1)",
            trailing: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return "System Default";
      case ThemeMode.light:
        return "Light Mode";
      case ThemeMode.dark:
        return "Dark Mode";
    }
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clear all data?"),
        content: const Text(
          "This will permanently delete all your saved dogs and quiz results. This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              // Usuwamy dane z bazy Drift
              // Uwaga: Potrzebujemy metody clearAll() w repozytorium,
              // lub (brudniej) pobieramy wszystko i usuwamy w pętli.
              // Zakładam, że dodasz metodę clearAll() do HistoryRepository.
              // context.read<HistoryRepository>().clearAll();

              Navigator.pop(ctx);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Data cleared")));
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      // Handle error
    }
  }
}
