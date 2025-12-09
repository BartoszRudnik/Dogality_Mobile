import 'package:cached_network_image/cached_network_image.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart'; // Import Twoich kolorów
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DogImage extends StatelessWidget {
  const DogImage({
    required this.imageUrl,
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.useHero = true,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final bool useHero;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final placeholderBgColor = isDark
        ? AppColors.surfaceDark
        : AppColors.backgroundLight;
    final iconColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;

    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Container(
        width: width,
        height: height,
        color: placeholderBgColor,
        child: const Center(
          child: CupertinoActivityIndicator(),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        color: placeholderBgColor,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pets,
              color: iconColor.withValues(alpha: 0.5),
              size: (width ?? 50) * 0.4,
            ),
            if ((width ?? 100) > 80) ...[
              const SizedBox(height: 4),
              Text(
                'No Image',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: iconColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (borderRadius != null) {
      imageWidget = ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }

    if (useHero) {
      return Hero(
        tag: imageUrl,
        transitionOnUserGestures: true,
        child: Material(
          color: Colors.transparent,
          child: imageWidget,
        ),
      );
    }

    return imageWidget;
  }
}
