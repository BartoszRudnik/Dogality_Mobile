import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/update_service.dart';
import 'package:dogality/features/adoption/presentation/pages/adoption_list_page.dart';
import 'package:dogality/features/deep_link/presentation/cubit/deep_link_cubit.dart';
import 'package:dogality/features/explore/presentation/page/explore_page.dart';
import 'package:dogality/features/history/presentation/page/history_page.dart';
import 'package:dogality/features/home/presentation/page/home_page.dart';
import 'package:dogality/features/my_dogs/presentation/page/my_dogs_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class MainWrapperPage extends HookWidget {
  const MainWrapperPage({this.initialIndex = 0, super.key});

  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    final currentIndex = useState(initialIndex);

    useEffect(
      () {
        context.read<DeepLinkCubit>().onAppReady();
        if (initialIndex == 1) {
          sl<AnalyticsService>().logExploreViewed().ignore();
        }
        return null;
      },
      [],
    );

    Future<void> onItemTapped(int index) async {
      if (index == 2 && !sl<UpdateService>().isAdoptionEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.adoptionComingSoon),
          ),
        );
        return;
      }

      currentIndex.value = index;

      final screenName = switch (index) {
        0 => 'Home_Tab',
        1 => 'Explore_Tab',
        2 => 'Adoption_Tab',
        3 => 'My_Dogs_Tab',
        4 => 'Profile_Tab',
        _ => 'Unknown_Tab',
      };

      await FirebaseAnalytics.instance.logScreenView(screenName: screenName);
      if (index == 1) {
        await sl<AnalyticsService>().logExploreViewed();
      }
    }

    final pages = useMemoized(
      () => <Widget>[
        const HomePage(),
        const ExplorePage(),
        const AdoptionListPage(),
        const MyDogsPage(),
        HistoryPage(onItemTapped: onItemTapped),
      ],
      [],
    );

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final navBgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final indicatorColor = AppColors.primary.withValues(alpha: 0.2);
    const selectedIconColor = AppColors.secondary;

    return PopScope(
      canPop: currentIndex.value == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        currentIndex.value = 0;
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex.value,
          onDestinationSelected: onItemTapped,
          backgroundColor: navBgColor,
          indicatorColor: indicatorColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.pets_outlined),
              selectedIcon: const Icon(Icons.pets, color: selectedIconColor),
              label: context.l10n.navQuiz,
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore, color: selectedIconColor),
              label: context.l10n.navExplore,
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(
                Icons.favorite,
                color: selectedIconColor,
              ),
              label: context.l10n.navAdopt,
            ),
            NavigationDestination(
              icon: const Icon(Icons.workspace_premium_outlined),
              selectedIcon: const Icon(
                Icons.workspace_premium,
                color: selectedIconColor,
              ),
              label: context.l10n.navMyDogs,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person, color: selectedIconColor),
              label: context.l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
