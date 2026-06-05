import 'package:collection/collection.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:dogality/features/dog_training/presentation/page/training_session_page.dart';
import 'package:dogality/features/dog_training/presentation/widget/dog_details_badges_section.dart';
import 'package:dogality/features/dog_training/presentation/widget/dog_details_empty_training_state.dart';
import 'package:dogality/features/dog_training/presentation/widget/dog_details_hero_section.dart';
import 'package:dogality/features/dog_training/presentation/widget/todays_training_card.dart';
import 'package:dogality/features/dog_training/presentation/widget/training_plan_card.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_avatar.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_menu.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/page/premium_paywall_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DogDetailsScreen extends HookWidget {
  const DogDetailsScreen({
    required this.dogId,
    required this.breed,
    super.key,
  });

  final String dogId;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DogProfileCubit, DogProfileState, DogProfile?>(
      selector: (state) => state is DogProfileLoaded ? state.dogs.firstWhereOrNull((dog) => dog.id == dogId) : null,
      builder: (context, dog) {
        if (dog == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return _DogDetailsContent(
          dog: dog,
          breed: breed,
        );
      },
    );
  }
}

class _DogDetailsContent extends HookWidget {
  const _DogDetailsContent({
    required this.dog,
    required this.breed,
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
          final hasPremiumAccess = context.select<PremiumCubit, bool>(
            (cubit) => cubit.state.hasAccess,
          );

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                backgroundColor: AppColors.secondary,
                leading: IconButton(
                  icon: CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.3),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                centerTitle: true,
                elevation: 0,
                actions: [
                  BlocListener<DogProfileCubit, DogProfileState>(
                    listener: (context, state) {
                      if (state is DogProfileDeleting) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: DogProfileCardMenu(
                        dog: dog,
                        iconColor: Colors.white,
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  title: Text(
                    dog.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      DogProfileCardAvatar(dog: dog),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black87,
                            ],
                            stops: [0.6, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'About ${dog.name}',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      DogDetailsHeroSection(
                        dog: dog,
                        breed: breed,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Today's Training",
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (todaysPlan != null)
                        TodaysTrainingCard(
                          hasPremiumAccess: hasPremiumAccess,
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
                          onLockedTap: () async {
                            final navigator = Navigator.of(context);

                            await sl<AnalyticsService>().logMyDogsLockedPlanTapped(
                              dogId: dog.id,
                              planId: todaysPlan.id,
                            );

                            final result = await navigator.push<bool>(
                              MaterialPageRoute<bool>(
                                builder: (context) => const PremiumPaywallPage(),
                              ),
                            );

                            await sl<AnalyticsService>().logMyDogsPaywallViewed(
                              source: 'training_plan',
                              dogId: dog.id,
                              planId: todaysPlan.id,
                            );

                            if (result == true && context.mounted) {
                              await _openPlanSession(
                                context: context,
                                dog: dog,
                                breed: breed,
                                plan: todaysPlan,
                                completedSessionIds: loaded.completedSessionIds,
                              );
                            }
                          },
                        )
                      else
                        const DogDetailsEmptyTrainingState(),

                      const SizedBox(height: 24),

                      DogDetailsBadgesSection(dog: dog),
                      const SizedBox(height: 24),
                      Text(
                        'All Plans',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      ...loaded.plans.map(
                        (plan) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: TrainingPlanCard(
                            hasPremiumAccess: hasPremiumAccess,
                            plan: plan,
                            completedSessionIds: loaded.completedSessionIds,
                            onTap: () => _openPlanSession(
                              context: context,
                              dog: dog,
                              breed: breed,
                              plan: plan,
                              completedSessionIds: loaded.completedSessionIds,
                            ),
                            onLockedTap: () async {
                              final navigator = Navigator.of(context);

                              await sl<AnalyticsService>().logMyDogsLockedPlanTapped(
                                dogId: dog.id,
                                planId: plan.id,
                              );

                              final result = await navigator.push<bool>(
                                MaterialPageRoute<bool>(
                                  builder: (context) => const PremiumPaywallPage(),
                                ),
                              );

                              await sl<AnalyticsService>().logMyDogsPaywallViewed(
                                source: 'training_plan',
                                dogId: dog.id,
                                planId: plan.id,
                              );

                              if (result == true && context.mounted) {
                                await _openPlanSession(
                                  context: context,
                                  dog: dog,
                                  breed: breed,
                                  plan: plan,
                                  completedSessionIds: loaded.completedSessionIds,
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ],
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
          planCategory: plan.category,
        ),
        settings: const RouteSettings(name: 'TrainingSessionPage'),
      ),
    );
  }
}
