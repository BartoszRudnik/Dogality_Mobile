import 'package:cached_network_image/cached_network_image.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart'; // Import Twoich kolorów
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DogImage extends StatelessWidget {
  const DogImage({
    required this.imageUrl,
    super.key,
    this.width,
    this.height,
    this.cacheWidth,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.useHero = true,
    this.heroTag,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final double? cacheWidth;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final bool useHero;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final placeholderBgColor = isDark
        ? AppColors.surfaceDark
        : AppColors.surfaceLight;
    final iconColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;
    final targetWidth = cacheWidth;
    final decodedWidth =
        targetWidth != null && targetWidth.isFinite && targetWidth > 0
        ? (targetWidth * MediaQuery.devicePixelRatioOf(context)).ceil()
        : null;

    Widget imageWidget = CachedNetworkImage(
      filterQuality: cacheWidth == null
          ? FilterQuality.high
          : FilterQuality.medium,
      cacheKey: imageUrl,
      imageUrl: imageUrl,
      memCacheWidth: decodedWidth,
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
      errorWidget: (context, url, error) => Center(
        child: Container(
          width: width,
          height: height,
          color: placeholderBgColor,
          child: Column(
            spacing: 8,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.pets,
                size: 40,
                color: Colors.red,
              ),
              if ((width ?? 100) > 80)
                Text(
                  context.l10n.imageUnavailable,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: iconColor,
                  ),
                ),
            ],
          ),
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
        tag: heroTag == null ? imageUrl : '$heroTag$imageUrl',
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
