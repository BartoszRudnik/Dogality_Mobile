import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BreedComparisonRow extends StatelessWidget {
  const BreedComparisonRow({
    super.key,
    required this.label,
    required this.valA,
    required this.valB,
    required this.icon,
  });

  final String label;
  final int valA;
  final int valB;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: LinearProgressIndicator(
                    value: valA / 5,
                    backgroundColor: Colors.grey[100],
                    valueColor: AlwaysStoppedAnimation(
                      valA > valB
                          ? const Color(0xFF2EC4B6)
                          : Colors.grey[400],
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: LinearProgressIndicator(
                  value: valB / 5,
                  backgroundColor: Colors.grey[100],
                  valueColor: AlwaysStoppedAnimation(
                    valB > valA
                        ? const Color(0xFF2EC4B6)
                        : Colors.grey[400],
                  ),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$valA/5",
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "$valB/5",
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
