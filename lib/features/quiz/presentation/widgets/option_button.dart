import 'package:dogality/features/quiz/presentation/widgets/question_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OptionButton extends StatelessWidget {
  final QuizOption option;
  final VoidCallback onTap;

  const OptionButton({
    super.key,
    required this.option,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: const Color(
          0xFF2EC4B6,
        ).withValues(alpha: 0.1), // Mint Splash
        highlightColor: const Color(0xFF2EC4B6).withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0), width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              if (option.icon != null) ...[
                Icon(option.icon, color: const Color(0xFF2EC4B6), size: 24),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Text(
                  option.label,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF011627),
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
