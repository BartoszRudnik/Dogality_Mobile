import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class BreedDetailsFAB extends StatelessWidget {
  const BreedDetailsFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BreedDetailsCubit, BreedDetailsState>(
      builder: (context, state) {
        var isFav = false;
        if (state is BreedDetailsLoaded) {
          isFav = state.isFavorite;
        }

        return FloatingActionButton.extended(
          onPressed: () async {
            final scaffoldMessenger = ScaffoldMessenger.of(context);

            await context.read<BreedDetailsCubit>().toggleFavorite();

            scaffoldMessenger
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    isFav
                        ? 'Removed from favorites'
                        : 'Saved to favorites!',
                  ),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
          backgroundColor: isFav
              ? Colors.redAccent
              : const Color(0xFF011627),
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: Colors.white,
          ),
          label: Text(
            isFav ? 'Saved' : 'Save Breed',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
        );
      },
    );
  }
}
