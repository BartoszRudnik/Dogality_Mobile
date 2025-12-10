import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/history/presentation/cubit/history_cubit.dart';
import 'package:dogality/features/history/presentation/widgets/saved_dog_card.dart';
import 'package:dogality/features/settings/presentation/pages/settings_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final emptyIconColor = isDark ? Colors.grey[800] : Colors.grey[300];
    final emptyTitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final emptySubtitleColor = isDark ? Colors.grey[600] : Colors.grey[400];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Dogality',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            color: theme.appBarTheme.iconTheme?.color,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SettingsPage(),
                settings: const RouteSettings(name: 'SettingsPage'),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state is HistoryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is HistoryEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: emptyIconColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: emptyTitleColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Take the quiz to find your soulmutt!',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: emptySubtitleColor,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is HistoryLoaded) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.results.length,
              itemBuilder: (context, index) {
                final result = state.results[index];

                return Dismissible(
                  key: Key(result.id.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (direction) async {
                    final historyCubit = context.read<HistoryCubit>();
                    final scaffoldMessenger = ScaffoldMessenger.of(context);

                    await historyCubit.clearById(
                      result.id!,
                    );

                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          '${result.topMatchBreed.name} removed',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () async {
                            await historyCubit.add(
                              result,
                            );
                          },
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.error,
                      ),
                    );
                  },
                  child: SavedDogCard(
                    heroTag: 'history',
                    result: result,
                    onDelete: () {},
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BreedDetailsPage(
                            heroTag: 'history',
                            breed: result.topMatchBreed,
                            matchPercentage: result.matchPercentage,
                          ),
                          settings: const RouteSettings(
                            name: 'BreedDetailsPage',
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
