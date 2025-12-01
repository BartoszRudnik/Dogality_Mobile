import 'package:dogality/features/quiz/presentation/widgets/option_button.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuizOption {
  final String label;
  final Object value;
  final IconData? icon;

  const QuizOption({required this.label, required this.value, this.icon});
}

class QuestionCard extends StatelessWidget {
  final String title;
  final String type;
  final List<QuizOption> options;
  final ValueChanged<Object> onAnswerSelected;

  const QuestionCard({
    super.key,
    required this.title,
    required this.type,
    required this.options,
    required this.onAnswerSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 4,
            margin: const EdgeInsets.only(bottom: 32),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF011627),
              height: 1.3,
            ),
          ),
          const Spacer(),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: options.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final option = options[index];

              return OptionButton(
                option: option,
                onTap: () => onAnswerSelected(option.value),
              );
            },
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
