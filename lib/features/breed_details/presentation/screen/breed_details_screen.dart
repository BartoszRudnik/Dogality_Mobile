import 'package:dogality/features/breed_details/presentation/helpers/section_header_style.dart';
import 'package:dogality/features/breed_details/presentation/widgets/affiliate_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/header_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/premium_locked_content.dart';
import 'package:dogality/features/breed_details/presentation/widgets/sliver_app_bar.dart';
import 'package:dogality/features/breed_details/presentation/widgets/stats_section.dart';
import 'package:dogality/features/breed_details/presentation/widgets/tags_wrap.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BreedDetailsScreen extends StatelessWidget {
  const BreedDetailsScreen({
    super.key,
    required this.breed,
    required this.matchPercentage,
  });

  final Breed breed;
  final int matchPercentage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          BreedDetailsAppBar(breed: breed),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderSection(
                    breed: breed,
                    matchPercentage: matchPercentage,
                  ),
                  const SizedBox(height: 32),
                  StatsSection(breed: breed),
                  const SizedBox(height: 32),
                  Text("Personality & Needs", style: sectionHeaderStyle),
                  const SizedBox(height: 16),
                  TagsWrap(breed: breed),
                  const SizedBox(height: 32),
                  PremiumLockedContent(
                    breedName: breed.name,
                    onUnlockTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Premium flow coming soon!"),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  Text("Essential Starter Pack", style: sectionHeaderStyle),
                  const SizedBox(height: 8),
                  Text(
                    "Recommended items for ${breed.name}'s specific needs.",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AffiliateSection(breed: breed),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Future Feature - "Find Breeders" lub "Save"
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Saved to Favorites!")),
          );
        },
        backgroundColor: const Color(0xFF011627),
        icon: const Icon(Icons.favorite_border, color: Colors.white),
        label: Text(
          "Save Breed",
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),
    );
  }
}
