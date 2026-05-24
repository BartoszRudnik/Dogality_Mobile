import 'package:dogality/features/history/presentation/widgets/my_reports_list.dart';
import 'package:dogality/features/history/presentation/widgets/saved_breed_list.dart';
import 'package:dogality/features/quiz_session_history/presentation/page/quiz_session_history_page.dart';
import 'package:dogality/features/settings/presentation/pages/settings_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class HistoryScreen extends HookWidget {
  const HistoryScreen({required this.onItemTapped, super.key});

  final void Function(int index) onItemTapped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'My Dogality',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.settings_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              color: theme.appBarTheme.iconTheme?.color,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsPage(),
                  settings: const RouteSettings(name: 'SettingsPage'),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            dividerHeight: 0,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'Quiz History'),
              Tab(text: 'Breeds'),
              Tab(text: 'Reports'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            QuizSessionHistoryPage(
              onItemTapped: onItemTapped,
            ),
            SavedBreedsList(
              onItemTapped: onItemTapped,
            ),
            const MyReportsList(),
          ],
        ),
      ),
    );
  }
}
