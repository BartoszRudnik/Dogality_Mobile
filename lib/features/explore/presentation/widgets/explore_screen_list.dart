import 'package:cached_network_image/cached_network_image.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class ExploreScreenList extends StatelessWidget {
  const ExploreScreenList({super.key, required this.state});

  final ExploreState state;

  @override
  Widget build(BuildContext context) {
    if (state is ExploreLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is ExploreError) {
      final errorState = state as ExploreError;

      return Center(child: Text(errorState.message));
    }

    if (state is ExploreLoaded) {
      final loadedState = state as ExploreLoaded;

      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        itemCount: loadedState.filteredBreeds.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final breed = loadedState.filteredBreeds[index];
          final isSelected = loadedState.selectedIds.contains(breed.id);
          final isSelectionMode = loadedState.isSelectionMode;

          return GestureDetector(
            onTap: () {
              if (isSelectionMode) {
                context.read<ExploreCubit>().toggleBreedSelection(breed.id);
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        BreedDetailsPage(breed: breed, matchPercentage: 0),
                  ),
                );
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE0F2F1) : Colors.white,

                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF2EC4B6)
                      : Colors.grey[200]!,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  if (isSelectionMode)
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? const Color(0xFF2EC4B6)
                            : Colors.grey[400],
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: breed.imageUrlEndpoint,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        breed.name,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  if (!isSelectionMode)
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Icon(
                        Icons.chevron_right,
                        color: Colors.grey[300],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }
    return const SizedBox.shrink();
  }
}
