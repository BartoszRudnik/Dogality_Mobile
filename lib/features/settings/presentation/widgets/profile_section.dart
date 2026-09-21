import 'dart:async';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/purchase_service.dart';
import 'package:dogality/features/auth/domain/entities/user_entity.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/settings/presentation/widgets/anonymous_user_banner.dart';
import 'package:dogality/features/settings/presentation/widgets/settings_page_settings_tile.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileSection extends StatelessWidget {
  const ProfileSection({
    super.key,
  });

  static final Uri _manageSubscriptionsUri = Uri.parse(
    'https://apps.apple.com/account/subscriptions',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final user = context.select<AuthCubit, UserEntity>(
      (cubit) => cubit.state.user,
    );

    return Column(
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
                    user.email.isNotEmpty ? user.email[0].toUpperCase() : 'U',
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
                      AutoSizeText(
                        user.email,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                      ),
                      Text(
                        l10n.profileAccountSecured,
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
            title: l10n.profileLogOut,
            iconColor: Colors.red,
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog.adaptive(
                  title: Text(l10n.profileLogOutTitle),
                  content: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(l10n.profileLogOutDescription),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l10n.cancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l10n.profileConfirm),
                    ),
                  ],
                ),
              );

              if ((confirm ?? false) && context.mounted) {
                await context.read<AuthCubit>().logOut();
              }
            },
          ),
          SettingsPageSettingsTile(
            icon: Icons.delete_outline,
            title: l10n.profileDeleteAccount,
            iconColor: Colors.red,
            onTap: () async {
              final authCubit = context.read<AuthCubit>();
              final credits = authCubit.state.user.reportCredits;
              final hasActiveSubscription = await _hasActiveSubscription();

              if (!context.mounted) return;

              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog.adaptive(
                  title: Text(l10n.profileDeleteAccountTitle),
                  content: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.profileDeleteAccountPermanent),
                        const SizedBox(height: 12),
                        Text(
                          hasActiveSubscription
                              ? l10n.profileActiveSubscriptionWarning
                              : l10n.profileSubscriptionWarning,
                        ),
                        if (credits > 0) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.orange.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber,
                                  color: Colors.orange,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.profileUnusedCredits(credits),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l10n.cancel),
                    ),
                    TextButton(
                      onPressed: () => _openManageSubscriptions(context),
                      child: Text(l10n.profileManageSubscription),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(
                        l10n.profileDeleteAccount,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if ((confirm ?? false) && context.mounted) {
                unawaited(_deleteAccount(context, authCubit));
              }
            },
          ),
        ],
        if (user.reportCredits > 0 || user.hasUnlimitedComparisons) ...[
          const SizedBox(height: 24),
          Text(
            l10n.profilePurchases,
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          if (user.hasUnlimitedComparisons)
            SettingsPageSettingsTile(
              icon: Icons.verified,
              iconColor: AppColors.primary,
              title: l10n.profileDecisionBundleActive,
              subtitle: l10n.profileUnlimitedComparisons,
              onTap: () {},
            ),
          if (user.reportCredits > 0)
            SettingsPageSettingsTile(
              icon: Icons.description_outlined,
              title: l10n.profileAvailableCredits,
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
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
                    fontSize: 14,
                  ),
                ),
              ),
              onTap: () {},
            ),
        ],
      ],
    );
  }

  Future<bool> _hasActiveSubscription() async {
    try {
      return await sl<PurchaseService>().hasActiveSubscription();
    } on Exception catch (_) {
      // Keep the cancellation guidance visible even when RevenueCat is unavailable.
      return false;
    }
  }

  Future<void> _openManageSubscriptions(BuildContext context) async {
    try {
      final launched = await launchUrl(
        _manageSubscriptionsUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        throw Exception('Could not open Apple Subscription Settings.');
      }
    } on Exception catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileManageSubscriptionError),
          behavior: SnackBarBehavior.fixed,
        ),
      );
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    AuthCubit authCubit,
  ) async {
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog.adaptive(
          content: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(context.l10n.profileDeletingAccount)),
            ],
          ),
        ),
      ),
    );

    try {
      await authCubit.deleteAccount();

      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileAccountDeleted),
          behavior: SnackBarBehavior.fixed,
        ),
      );
    } on Object catch (_) {
      if (!context.mounted) return;

      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.profileDeleteAccountFailed),
          behavior: SnackBarBehavior.fixed,
          action: SnackBarAction(
            label: context.l10n.tryAgain,
            onPressed: () => unawaited(_deleteAccount(context, authCubit)),
          ),
        ),
      );
    }
  }
}
