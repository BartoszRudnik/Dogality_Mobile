import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/home/presentation/widgets/dogality_bottom_navigation.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class AdaptiveNavigationScaffold extends StatelessWidget {
  const AdaptiveNavigationScaffold({
    required this.body,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final Widget body;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= DogalityLayout.navigationBreakpoint;
      final labels = [
        context.l10n.navQuiz,
        context.l10n.navExplore,
        context.l10n.navAdopt,
        context.l10n.navMyDogs,
        context.l10n.navProfile,
      ];
      const icons = [
        Icons.pets_outlined,
        Icons.explore_outlined,
        Icons.favorite_border,
        Icons.workspace_premium_outlined,
        Icons.person_outline,
      ];
      return Scaffold(
        // The body always occupies the same element slot. Resizing must not
        // dispose a tab, its Cubits, controllers, or pending operations.
        body: SafeArea(
          top: false,
          bottom: false,
          child: Row(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, viewport) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: Size(viewport.maxWidth, viewport.maxHeight),
                    ),
                    child: body,
                  ),
                ),
              ),
              if (wide)
                SafeArea(
                  child: SizedBox(
                    width: 96,
                    child: NavigationRail(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: onDestinationSelected,
                      scrollable: true,
                      indicatorColor: AppColors.primary.withValues(alpha: 0.2),
                      selectedIconTheme: IconThemeData(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      labelType: NavigationRailLabelType.selected,
                      destinations: [
                        for (var index = 0; index < labels.length; index++)
                          NavigationRailDestination(
                            icon: Tooltip(
                              message: labels[index],
                              child: Icon(icons[index]),
                            ),
                            label: SizedBox(
                              width: 80,
                              child: Text(
                                labels[index],
                                textAlign: TextAlign.center,
                                softWrap: true,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : DogalityBottomNavigation(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
      );
    },
  );
}
