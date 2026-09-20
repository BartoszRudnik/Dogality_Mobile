import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AffiliateCard extends StatelessWidget {
  const AffiliateCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.buttonText,
    required this.affiliateUrl,
    required this.breedId,
    required this.productType,
    super.key,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final String buttonText;
  final String affiliateUrl;
  final String breedId;
  final String productType;

  Future<void> _launchUrl(BuildContext context) async {
    sl<AnalyticsService>()
        .logAffiliateProductTapped(
          breedId: breedId,
          productType: productType,
        )
        .ignore();

    try {
      final url = Uri.parse(affiliateUrl);

      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception();
      }
    } on Exception catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text(context.l10n.affiliateOpenFailed)),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.fixed,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark
        ? AppColors.surfaceDark
        : AppColors.backgroundLight;
    final borderColor = isDark ? Colors.grey[800]! : Colors.grey[200]!;
    final subtitleColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;

    return GestureDetector(
      onTap: () => _launchUrl(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor, // Dynamiczne tło
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl,
                width: 48,
                height: 48,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Container(
                  width: 48,
                  height: 48,
                  color: borderColor,
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: subtitleColor,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subtitleColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$buttonText \u2197',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
