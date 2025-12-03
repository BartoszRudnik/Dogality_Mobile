import 'package:dogality/features/explore/presentation/page/explore_page.dart';
import 'package:dogality/features/history/presentation/page/history_page.dart';
import 'package:dogality/features/home/presentation/page/home_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';

class MainWrapperPage extends StatefulWidget {
  const MainWrapperPage({super.key});

  @override
  State<MainWrapperPage> createState() => _MainWrapperPageState();
}

class _MainWrapperPageState extends State<MainWrapperPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    ExplorePage(),
    HistoryPage(),
  ];

  Future<void> _onItemTapped(int index) async {
    setState(() {
      _currentIndex = index;
    });

    String screenName;
    switch (index) {
      case 0:
        screenName = 'Home_Tab';
      case 1:
        screenName = 'Explore_Tab';
      case 2:
        screenName = 'Profile_Tab';
      default:
        screenName = 'Unknown_Tab';
    }

    await FirebaseAnalytics.instance.logScreenView(screenName: screenName);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final navBgColor = isDark ? AppColors.surfaceDark : Colors.white;
    final indicatorColor = AppColors.primary.withValues(alpha: 0.2);
    const selectedIconColor = AppColors.secondary;

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        setState(() {
          _currentIndex = 0;
        });
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onItemTapped,
          backgroundColor: navBgColor,
          indicatorColor: indicatorColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets, color: selectedIconColor),
              label: 'Quiz',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore, color: selectedIconColor),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: selectedIconColor),
              label: 'My Dogality',
            ),
          ],
          labelBehavior:
              NavigationDestinationLabelBehavior.onlyShowSelected,
        ),
      ),
    );
  }
}
