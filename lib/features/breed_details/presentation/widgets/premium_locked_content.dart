import 'dart:ui';

import 'package:dogality/features/breed_details/presentation/widgets/blurry_line.dart';
import 'package:dogality/features/breed_details/presentation/widgets/feature_icon.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PremiumLockedContent extends StatelessWidget {
  final String breedName;
  final VoidCallback onUnlockTap;
  final bool isUnlocked;

  const PremiumLockedContent({
    super.key,
    required this.breedName,
    required this.onUnlockTap,
    this.isUnlocked = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isUnlocked) {
      return Container(
        padding: const EdgeInsets.all(16),
        color: const Color(0xFFE0F2F1),
        child: const Center(child: Text("✅ Full Report Unlocked!")),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2EC4B6).withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlurryLine(width: 200, height: 24),
                  const SizedBox(height: 16),
                  BlurryLine(width: double.infinity),
                  const SizedBox(height: 8),
                  BlurryLine(width: double.infinity),
                  const SizedBox(height: 8),
                  BlurryLine(width: 250),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      FeatureIcon(
                        icon: Icons.health_and_safety,
                        label: "Health Risks",
                      ),
                      const SizedBox(width: 16),
                      FeatureIcon(
                        icon: Icons.psychology,
                        label: "Training Plan",
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  BlurryLine(width: double.infinity),
                ],
              ),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                child: Container(
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.4),
                      Colors.white.withValues(alpha: 0.95),
                    ],
                    stops: const [0.0, 0.6],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF011627),
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        color: Color(0xFF2EC4B6),
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Unlock Full $breedName Report",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF011627),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: Text(
                        "Get a personalized adoption blueprint: Training plan, hidden health costs & personality deep-dive.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 220,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: onUnlockTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2EC4B6),
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Get it for \$2.99",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "One-time payment. Yours forever.",
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
