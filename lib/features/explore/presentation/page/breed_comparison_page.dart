import 'package:dogality/features/explore/presentation/widgets/breed_comparison_header.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_comparison_row.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BreedComparisonPage extends StatelessWidget {
  final Breed breedA;
  final Breed breedB;

  const BreedComparisonPage({
    super.key,
    required this.breedA,
    required this.breedB,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Comparison",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: BreedComparisonHeader(breed: breedA)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    "VS",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w900,
                      color: Colors.grey[300],
                      fontSize: 20,
                    ),
                  ),
                ),
                Expanded(child: BreedComparisonHeader(breed: breedB)),
              ],
            ),
            const SizedBox(height: 32),
            BreedComparisonRow(
              label: "Energy Level",
              valA: breedA.specs.energyLevel,
              valB: breedB.specs.energyLevel,
              icon: Icons.flash_on,
            ),
            BreedComparisonRow(
              label: "Size",
              valA: breedA.specs.size,
              valB: breedB.specs.size,
              icon: Icons.height,
            ),
            BreedComparisonRow(
              label: "Trainability",
              valA: breedA.specs.trainability,
              valB: breedB.specs.trainability,
              icon: Icons.school,
            ),
            BreedComparisonRow(
              label: "Good with Kids",
              valA: breedA.specs.kidsFriendly,
              valB: breedB.specs.kidsFriendly,
              icon: Icons.child_care,
            ),
            BreedComparisonRow(
              label: "Barking",
              valA: breedA.specs.barkingLevel,
              valB: breedB.specs.barkingLevel,
              icon: Icons.volume_up,
            ),
            BreedComparisonRow(
              label: "Grooming",
              valA: breedA.specs.groomingNeeds,
              valB: breedB.specs.groomingNeeds,
              icon: Icons.cut,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    "Quick Summary",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${breedA.name} is generally ${_compareText(breedA, breedB)}. Choose ${breedB.name} if you prefer ${_preferenceText(breedB)}.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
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

  String _compareText(Breed a, Breed b) {
    if (a.specs.energyLevel > b.specs.energyLevel) return "more energetic";
    if (a.specs.size > b.specs.size) return "larger";
    return "different in style";
  }

  String _preferenceText(Breed b) {
    if (b.specs.energyLevel < 3) return "a calmer companion";
    if (b.specs.groomingNeeds > 3) return "grooming routines";
    return "something specific";
  }
}
