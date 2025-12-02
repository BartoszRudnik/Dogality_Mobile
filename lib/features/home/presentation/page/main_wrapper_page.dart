import 'package:dogality/features/explore/presentation/page/explore_page.dart';
import 'package:dogality/features/history/presentation/page/history_page.dart';
import 'package:dogality/features/home/presentation/page/home_page.dart';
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

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    String screenName;
    switch (index) {
      case 0:
        screenName = 'Home_Tab';
        break;
      case 1:
        screenName = 'Explore_Tab';
        break;
      case 2:
        screenName = 'Profile_Tab';
        break;
      default:
        screenName = 'Unknown_Tab';
    }

    FirebaseAnalytics.instance.logScreenView(screenName: screenName);
  }

  @override
  Widget build(BuildContext context) {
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
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFF2EC4B6).withValues(alpha: 0.2),
          elevation: 3,
          shadowColor: Colors.black54,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets, color: Color(0xFF011627)),
              label: 'Quiz',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore, color: Color(0xFF011627)),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: Color(0xFF011627)),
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
