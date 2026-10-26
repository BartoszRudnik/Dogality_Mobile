import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/core/services/share_service.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class BreedDetailsAppBar extends StatelessWidget {
  const BreedDetailsAppBar({
    required this.breed,
    required this.matchPercentage,
    this.dominantColor,
    this.expandedHeight = 350,
    this.heroTag,
    super.key,
  });

  final Breed breed;
  final int matchPercentage;
  final Color? dominantColor;
  final double expandedHeight;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: true,
      backgroundColor: AppColors.secondary,
      leading: IconButton(
        icon: CircleAvatar(
          backgroundColor: Colors.black.withValues(
            alpha: 0.3,
          ),
          child: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(
                alpha: 0.3,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.share, color: Colors.white, size: 20),
          ),
          tooltip: context.l10n.breedDetailsShareResult,
          onPressed: () async {
            await sl<ShareService>().shareBreedResult(
              context: context,
              breed: breed,
              matchPercentage: matchPercentage,
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          breed.name,
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            DogImage(
              imageUrl: breed.imageUrlEndpoint,
              heroTag: heroTag,
              fit: MediaQuery.sizeOf(context).width >= 600
                  ? BoxFit.contain
                  : BoxFit.cover,
              cacheWidth: MediaQuery.sizeOf(context).width,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,

                    dominantColor?.withValues(alpha: 0.9) ?? Colors.black87,
                  ],
                  stops: const [0.6, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
