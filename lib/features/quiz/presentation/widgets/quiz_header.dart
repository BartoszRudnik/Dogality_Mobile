import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuizHeader extends StatelessWidget {
  const QuizHeader({
    super.key,
    required this.progress,
    required this.currentIndex,
    required this.quizQuestionsLength,
  });

  final double progress;
  final int currentIndex;
  final int quizQuestionsLength;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Question ${currentIndex + 1}",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                "$quizQuestionsLength",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF2EC4B6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
