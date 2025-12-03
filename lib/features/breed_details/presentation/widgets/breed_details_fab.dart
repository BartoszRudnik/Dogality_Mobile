import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BreedDetailsFAB extends StatelessWidget {
  const BreedDetailsFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BreedDetailsCubit, BreedDetailsState>(
      builder: (context, state) {
        final isFav = state is BreedDetailsLoaded && state.isFavorite;
        final theme = Theme.of(context);

        return FloatingActionButton.extended(
          onPressed: () async {
            final cubit = context.read<BreedDetailsCubit>();
            final wasFavorite = isFav;

            await cubit.toggleFavorite();

            if (context.mounted) {
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      wasFavorite
                          ? 'Removed from favorites'
                          : 'Saved to favorites!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    duration: const Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.secondary,
                  ),
                );
            }
          },
          backgroundColor: isFav ? AppColors.error : AppColors.secondary,
          foregroundColor: Colors.white,
          icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
          label: Text(
            isFav ? 'Saved' : 'Save Breed',
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}
