import 'package:collection/collection.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:dogality/features/dog_training/presentation/page/training_session_page.dart';
import 'package:dogality/features/dog_training/presentation/widget/todays_training_card.dart';
import 'package:dogality/features/dog_training/presentation/widget/training_plan_card.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_menu.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DogProfileScreen extends HookWidget {
  const DogProfileScreen({
    required this.dog,
    required this.breed,
    super.key,
  });

  final DogProfile dog;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<DogTrainingCubit>();

    final userId = useMemoized(
      () => context.read<AuthCubit>().state.user.id,
    );

    useEffect(
      () {
        cubit
            .load(
              dogId: dog.id,
              breedTags: breed.tags,
              breedSpecs: breed.specs,
              userId: userId,
            )
            .ignore();

        return null;
      },
      [cubit, dog.id, breed.id, userId],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          dog.name,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          BlocProvider<DogProfileCubit>(
            create: (context) => sl(),
            child: BlocListener<DogProfileCubit, DogProfileState>(
              listener: (context, state) {
                if (state is DogProfileDeleting) {
                  Navigator.of(context).pop();
                }
              },
              child: DogProfileCardMenu(
                dog: dog,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<DogTrainingCubit, DogTrainingState>(
        builder: (context, state) {
          if (state is DogTrainingLoading || state is DogTrainingInitial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is DogTrainingError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final loaded = state as DogTrainingLoaded;
          final todaysPlan = loaded.todaysPlan;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _DogHeroSection(
                dog: dog,
                breed: breed,
                completedCount: loaded.completedSessionIds.length,
              ),
              const SizedBox(height: 24),
              Text(
                "Today's Training",
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (todaysPlan != null)
                TodaysTrainingCard(
                  plan: todaysPlan,
                  isCompleted: todaysPlan.sessions.every(
                    (session) => loaded.completedSessionIds.contains(session.id),
                  ),
                  onTap: () => _openPlanSession(
                    context: context,
                    dog: dog,
                    breed: breed,
                    plan: todaysPlan,
                    completedSessionIds: loaded.completedSessionIds,
                  ),
                )
              else
                const _EmptyTrainingState(),
              const SizedBox(height: 24),
              Text(
                'All Plans',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ...loaded.plans.map(
                (plan) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TrainingPlanCard(
                    plan: plan,
                    completedSessionIds: loaded.completedSessionIds,
                    onTap: () => _openPlanSession(
                      context: context,
                      dog: dog,
                      breed: breed,
                      plan: plan,
                      completedSessionIds: loaded.completedSessionIds,
                    ),
                    onLockedTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Premium trainings coming soon.'),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openPlanSession({
    required BuildContext context,
    required DogProfile dog,
    required Breed breed,
    required TrainingPlan plan,
    required List<String> completedSessionIds,
  }) async {
    final todaysSession = plan.sessions.firstWhereOrNull(
      (session) => !completedSessionIds.contains(session.id),
    );

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => TrainingSessionPage(
          title: plan.title,
          session: todaysSession ?? plan.sessions.first,
          dogProfile: dog,
        ),
      ),
    );
  }
}

class _DogHeroSection extends StatelessWidget {
  const _DogHeroSection({
    required this.dog,
    required this.breed,
    required this.completedCount,
  });

  final DogProfile dog;
  final Breed breed;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundImage: dog.photoUrl != null && dog.photoUrl!.isNotEmpty ? NetworkImage(dog.photoUrl!) : null,
            child: (dog.photoUrl == null || dog.photoUrl!.isEmpty) ? const Icon(Icons.pets) : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dog.name,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  breed.name,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  '$completedCount sessions completed',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTrainingState extends StatelessWidget {
  const _EmptyTrainingState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Text(
        'No training plans available for this dog yet.',
      ),
    );
  }
}
