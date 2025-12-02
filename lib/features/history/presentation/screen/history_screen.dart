import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/history/domain/repositories/history_repository.dart';
import 'package:dogality/features/history/presentation/cubit/history_cubit.dart';
import 'package:dogality/features/history/presentation/widgets/saved_dog_card.dart';
import 'package:dogality/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'My Dogality',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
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
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No favorites yet',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Take the quiz to find your soulmutt!',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[400],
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
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (direction) async {
                    final scaffoldMessenger = ScaffoldMessenger.of(context);

                    await context.read<HistoryRepository>().deleteResult(
                      result.id!,
                    );

                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          '${result.topMatchBreed.name} removed',
                        ),
                      ),
                    );
                  },
                  child: SavedDogCard(
                    result: result,
                    onDelete: () {},
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BreedDetailsPage(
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
