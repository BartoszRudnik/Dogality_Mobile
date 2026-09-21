import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AnonymousUserBanner extends StatelessWidget {
  const AnonymousUserBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const lightBg = Color(0xFFFFF4E5);
    const lightBorder = Color(0xFFFFCC80);
    const lightIconBg = Colors.white;
    final lightTitleColor = Colors.orange[900];
    final lightTextColor = Colors.orange[900]?.withValues(alpha: 0.8);

    final darkBg = AppColors.primary.withValues(alpha: 0.15);
    final darkBorder = AppColors.primary.withValues(alpha: 0.3);
    final darkIconBg = Colors.white.withValues(alpha: 0.1);
    const darkTitleColor = AppColors.primary;
    final darkTextColor = Colors.grey[300];

    final bgColor = isDark ? darkBg : lightBg;
    final borderColor = isDark ? darkBorder : lightBorder;
    final iconBgColor = isDark ? darkIconBg : lightIconBg;
    final titleColor = isDark ? darkTitleColor : lightTitleColor;
    final textColor = isDark ? darkTextColor : lightTextColor;
    final iconColor = isDark ? AppColors.primary : Colors.orange;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (!state.user.isAnonymous) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const LoginPage(),
                    settings: const RouteSettings(name: 'LoginPage'),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.shield_outlined,
                        color: iconColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.authGuestAccount,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.l10n.authGuestAccountDescription,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: iconColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
