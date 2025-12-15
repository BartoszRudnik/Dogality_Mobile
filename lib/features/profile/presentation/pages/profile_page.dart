import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/settings/presentation/widgets/anonymous_user_banner.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_settings_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.select((AuthCubit cubit) => cubit.state.user);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: isDark
              ? AppColors.textDarkPrimary
              : AppColors.textLightPrimary,
          fontSize: 24,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AnonymousUserBanner(),
            if (!user.isAnonymous) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.1,
                      ),
                      child: Text(
                        user.email.isNotEmpty
                            ? user.email[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.email,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Account Secured',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SettingsPageSettingsTile(
                icon: Icons.logout,
                title: 'Log Out',
                iconColor: Colors.red,
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text(
                        'Log Out?',
                      ),
                      content: const Text(
                        'Are you sure you want to log out?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Confirm'),
                        ),
                      ],
                    ),
                  );

                  if ((confirm ?? false) && context.mounted) {
                    await context.read<AuthCubit>().logOut();
                  }
                },
              ),
            ],
            Text(
              'YOUR DATA',
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            SettingsPageSettingsTile(
              icon: Icons.favorite_border,
              title: 'Favorite Breeds',
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            SettingsPageSettingsTile(
              icon: Icons.history,
              title: 'Comparison History',
              onTap: () {
                // TODO: Navigate to history
              },
            ),
            if (user.reportCredits > 0 || user.hasUnlimitedComparisons) ...[
              const SizedBox(height: 24),
              Text(
                'PURCHASES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              if (user.hasUnlimitedComparisons)
                SettingsPageSettingsTile(
                  icon: Icons.verified,
                  iconColor: AppColors.primary,
                  title: 'Decision Bundle (Active)',
                  subtitle: 'Unlimited AI Comparisons',
                  onTap: () {},
                ),
              if (user.reportCredits > 0)
                SettingsPageSettingsTile(
                  icon: Icons.description_outlined,
                  title: 'Available Reports',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${user.reportCredits}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  onTap: () {},
                ),
            ],
          ],
        ),
      ),
    );
  }
}
