import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class DogalityBottomNavigation extends StatelessWidget {
  const DogalityBottomNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      indicatorColor: AppColors.primary.withValues(alpha: 0.2),
      elevation: 0,
      shadowColor: Colors.transparent,
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.pets_outlined),
          selectedIcon: const Icon(Icons.pets, color: AppColors.secondary),
          label: context.l10n.navQuiz,
        ),
        NavigationDestination(
          icon: const Icon(Icons.explore_outlined),
          selectedIcon: const Icon(Icons.explore, color: AppColors.secondary),
          label: context.l10n.navExplore,
        ),
        NavigationDestination(
          icon: const Icon(Icons.favorite_border),
          selectedIcon: const Icon(Icons.favorite, color: AppColors.secondary),
          label: context.l10n.navAdopt,
        ),
        NavigationDestination(
          icon: const Icon(Icons.workspace_premium_outlined),
          selectedIcon: const Icon(
            Icons.workspace_premium,
            color: AppColors.secondary,
          ),
          label: context.l10n.navMyDogs,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person, color: AppColors.secondary),
          label: context.l10n.navProfile,
        ),
      ],
    );
  }
}
