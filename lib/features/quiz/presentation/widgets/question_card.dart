import 'package:dogality/features/quiz/presentation/widgets/option_button.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class QuizOption {
  const QuizOption({required this.label, required this.value, this.icon});
  final String label;
  final Object value;
  final IconData? icon;
}

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    required this.title,
    required this.type,
    required this.options,
    required this.onAnswerSelected,
    super.key,
  });

  final String title;
  final String type;
  final List<QuizOption> options;
  final ValueChanged<Object> onAnswerSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final titleColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.secondary;
    final handleBarColor = isDark ? Colors.grey[700] : Colors.grey[200];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          if (!isDark)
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
              color: handleBarColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            // Styl: Poppins 22px W600 (headlineSmall)
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: titleColor,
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
