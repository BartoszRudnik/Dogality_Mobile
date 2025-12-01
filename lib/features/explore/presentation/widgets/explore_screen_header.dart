import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class ExploreScreenHeader extends StatelessWidget {
  const ExploreScreenHeader({
    super.key,
    required this.isSelectionMode,
    required this.count,
  });

  final bool isSelectionMode;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Dogopedia",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF011627),
                ),
              ),

              TextButton.icon(
                onPressed: () =>
                    context.read<ExploreCubit>().toggleSelectionMode(),
                icon: Icon(
                  isSelectionMode ? Icons.close : Icons.compare_arrows,
                  size: 20,
                  color: isSelectionMode
                      ? Colors.redAccent
                      : const Color(0xFF2EC4B6),
                ),
                label: Text(
                  isSelectionMode ? "Cancel ($count/2)" : "Compare",
                  style: GoogleFonts.poppins(
                    color: isSelectionMode
                        ? Colors.redAccent
                        : const Color(0xFF2EC4B6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: isSelectionMode
                      ? Colors.red[50]
                      : const Color(0xFF2EC4B6).withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (!isSelectionMode)
            TextField(
              onChanged: (value) =>
                  context.read<ExploreCubit>().searchBreeds(value),
              decoration: InputDecoration(
                hintText: "Search breeds...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF8F9FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 16,
                ),
              ),
            ),
          if (isSelectionMode)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                "Select exactly 2 breeds to compare.",
                style: GoogleFonts.poppins(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
