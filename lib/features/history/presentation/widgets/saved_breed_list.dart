import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/history/presentation/cubit/breeds_history_cubit.dart';
import 'package:dogality/features/history/presentation/widgets/saved_dog_card.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SavedBreedsList extends StatelessWidget {
  const SavedBreedsList({
    required this.onItemTapped,
    super.key,
  });

  final void Function(int index) onItemTapped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final emptyTitleColor = theme.colorScheme.onSurface;
    final emptySubtitleColor = theme.colorScheme.onSurfaceVariant;

    return BlocBuilder<BreedsHistoryCubit, BreedsHistoryState>(
      builder: (context, state) {
        if (state is BreedsHistoryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is BreedsHistoryError) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.errorGeneric, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => context.read<BreedsHistoryCubit>().retry(),
                    child: Text(context.l10n.tryAgain),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is BreedsHistoryEmpty) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Dogi(
                    mood: DogiMood.sleeping,
                    screen: 'saved_breeds',
                    contextName: 'favorites_empty',
                    size: 140,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.historyNoFavorites,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: emptyTitleColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.historyNoFavoritesDescription,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: emptySubtitleColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () {
                      onItemTapped(1);
                    },
                    icon: const Icon(Icons.pets),
                    label: Text(context.l10n.historyExploreBreeds),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is BreedsHistoryLoaded) {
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
                  final historyCubit = context.read<BreedsHistoryCubit>();
                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                  final removedLabel = context.l10n.historyBreedRemoved(
                    result.topMatchBreed.name,
                  );
                  final undoLabel = context.l10n.historyUndo;

                  await historyCubit.clearById(result.id!);

                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        removedLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      action: SnackBarAction(
                        label: undoLabel,
                        onPressed: () async {
                          await historyCubit.add(result);
                        },
                      ),
                      behavior: SnackBarBehavior.fixed,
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
    );
  }
}
