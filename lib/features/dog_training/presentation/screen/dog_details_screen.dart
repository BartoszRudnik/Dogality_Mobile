import 'package:collection/collection.dart';
import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/presentation/widgets/visible_once.dart';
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
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi_message.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_avatar.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_menu.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/page/premium_paywall_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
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
    final languageCode = Localizations.localeOf(context).languageCode;
    final lastKnownDog = useRef<DogProfile?>(null);
    final localizedBreed = useFuture(
      useMemoized(
        () => sl<BreedsRepository>().getBreedById(breed.id),
        [breed.id, languageCode],
      ),
    );
    return BlocSelector<DogProfileCubit, DogProfileState, DogProfile?>(
      selector: (state) {
        final dog = switch (state) {
          DogProfileLoaded(:final dogs) ||
          DogProfileSaving(:final dogs) ||
          DogProfileDeleting(:final dogs) => dogs.firstWhereOrNull(
            (dog) => dog.id == dogId,
          ),
          DogProfileError() => lastKnownDog.value,
          _ => null,
        };
        if (dog != null) lastKnownDog.value = dog;
        return dog;
      },
      builder: (context, dog) {
        if (dog == null) {
          return const Scaffold(
            body: DogalityContent(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        return _DogDetailsContent(
          dog: dog,
          breed: localizedBreed.data ?? breed,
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
    final contentLocale = context.watch<LocaleCubit>().contentLanguageCode;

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
      [cubit, dog.id, breed.id, userId, contentLocale],
    );

    return Scaffold(
      body: DogalityContent(
        child: BlocBuilder<DogTrainingCubit, DogTrainingState>(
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
                    localizedErrorMessage(context, state.message),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final loaded = state as DogTrainingLoaded;
            final todaysPlan = loaded.todaysPlan;
            final nextSession = loaded.nextSession;
            final nextPremiumPlan = loaded.plans.firstWhereOrNull(
              (plan) => !plan.isFree && !loaded.isPlanCompleted(plan),
            );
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
                    Container(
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
                          dog.isConsidering
                              ? context.l10n.trainingConsideringBreed(
                                  breed.name,
                                )
                              : context.l10n.trainingAboutDog(dog.name),
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        DogDetailsHeroSection(
                          dog: dog,
                          breed: breed,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          todaysPlan == null
                              ? context.l10n.myDogsTrainingPlan
                              : loaded.trainingFocus == null
                              ? dog.isConsidering
                                    ? context.l10n.trainingExploreRoutineDays(
                                        todaysPlan.sessions.length,
                                      )
                                    : context.l10n.trainingYourPlanDays(
                                        todaysPlan.sessions.length,
                                      )
                              : dog.isConsidering
                              ? context.l10n.trainingExploreFocus(
                                  _focusLabel(context, loaded.trainingFocus!),
                                )
                              : context.l10n.trainingDogPlanDays(
                                  dog.name,
                                  todaysPlan.sessions.length,
                                  _focusLabel(context, loaded.trainingFocus!),
                                ),
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        if (todaysPlan != null)
                          TodaysTrainingCard(
                            hasPremiumAccess: hasPremiumAccess,
                            plan: todaysPlan,
                            sessionTitle: nextSession?.title,
                            day: nextSession?.day,
                            completedDays: loaded.completedDaysInActivePlan,
                            isCompleted: loaded.activePlanCompleted,
                            onTap: () => _openPlanSession(
                              context: context,
                              dog: dog,
                              breed: breed,
                              plan: todaysPlan,
                              completedSessionIds: loaded.completedSessionIds,
                            ),
                            onLockedTap: () async {
                              final navigator = Navigator.of(context);

                              await sl<AnalyticsService>()
                                  .logMyDogsLockedPlanTapped(
                                    dogId: dog.id,
                                    planId: todaysPlan.id,
                                  );

                              final result = await navigator.push<bool>(
                                MaterialPageRoute<bool>(
                                  builder: (context) => PremiumPaywallPage(
                                    source: 'training_plan',
                                    dogName: dog.name,
                                    nextPlanTitle: todaysPlan.title,
                                    nextSessionTitle:
                                        nextSession?.title ??
                                        todaysPlan.sessions.first.title,
                                    planDays: todaysPlan.sessions.length,
                                  ),
                                ),
                              );

                              if (result == true && context.mounted) {
                                await _openPlanSession(
                                  context: context,
                                  dog: dog,
                                  breed: breed,
                                  plan: todaysPlan,
                                  completedSessionIds:
                                      loaded.completedSessionIds,
                                );
                              }
                            },
                            isPreview: dog.isConsidering,
                          )
                        else
                          const DogDetailsEmptyTrainingState(),

                        if (loaded.completedFreePlan != null &&
                            !hasPremiumAccess &&
                            nextPremiumPlan != null) ...[
                          const SizedBox(height: 12),
                          DogiMessage(
                            mood: DogiMood.happy,
                            screen: 'dog_details',
                            contextName: 'premium_discovery',
                            message: context.l10n.dogiPremium,
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.trainingFreePlanCompletedDays(
                                      dog.name,
                                      loaded.completedFreePlan!.sessions.length,
                                    ),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    context.l10n.trainingKeepMomentum(
                                      nextPremiumPlan.title,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.l10n.trainingUnlockRoutineDays(
                                      nextPremiumPlan.sessions.length,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  VisibleOnce(
                                    key: ValueKey(
                                      'premium-offer-${dog.id}-${nextPremiumPlan.id}',
                                    ),
                                    onVisible: () => sl<AnalyticsService>()
                                        .logPremiumMascotOfferViewed(
                                          planId: nextPremiumPlan.id,
                                        )
                                        .ignore(),
                                    child: FilledButton(
                                      onPressed: () async {
                                        sl<AnalyticsService>()
                                            .logPremiumMascotOfferTapped(
                                              planId: nextPremiumPlan.id,
                                            )
                                            .ignore();
                                        sl<AnalyticsService>()
                                            .logMyDogsLockedPlanTapped(
                                              dogId: dog.id,
                                              planId: nextPremiumPlan.id,
                                            )
                                            .ignore();
                                        if (!context.mounted) return;
                                        await Navigator.of(context).push<bool>(
                                          MaterialPageRoute<bool>(
                                            builder: (_) => PremiumPaywallPage(
                                              source: 'free_plan_completed',
                                              dogName: dog.name,
                                              nextPlanTitle:
                                                  nextPremiumPlan.title,
                                              nextSessionTitle: nextPremiumPlan
                                                  .sessions
                                                  .first
                                                  .title,
                                              planDays: nextPremiumPlan
                                                  .sessions
                                                  .length,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        context.l10n.trainingUnlockNextPlan,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        DogDetailsBadgesSection(dog: dog),
                        const SizedBox(height: 24),
                        Text(
                          dog.isConsidering
                              ? context.l10n.trainingRoutinesToPreview
                              : hasPremiumAccess
                              ? context.l10n.trainingMorePlans
                              : context.l10n.trainingMorePlansToExplore,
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

                                await sl<AnalyticsService>()
                                    .logMyDogsLockedPlanTapped(
                                      dogId: dog.id,
                                      planId: plan.id,
                                    );

                                final result = await navigator.push<bool>(
                                  MaterialPageRoute<bool>(
                                    builder: (context) => PremiumPaywallPage(
                                      source: 'training_plan',
                                      dogName: dog.name,
                                      nextPlanTitle: plan.title,
                                      nextSessionTitle:
                                          plan.sessions.first.title,
                                      planDays: plan.sessions.length,
                                    ),
                                  ),
                                );

                                if (result == true && context.mounted) {
                                  await _openPlanSession(
                                    context: context,
                                    dog: dog,
                                    breed: breed,
                                    plan: plan,
                                    completedSessionIds:
                                        loaded.completedSessionIds,
                                  );
                                }
                              },
                              isPreview: dog.isConsidering,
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
          planId: plan.id,
          isFree: plan.isFree,
          isPreview: dog.isConsidering,
        ),
        settings: const RouteSettings(name: 'TrainingSessionPage'),
      ),
    );
  }

  String _focusLabel(BuildContext context, String focus) => switch (focus) {
    'leash' => context.l10n.addDogFocusLeash,
    'recall' => context.l10n.addDogFocusRecall,
    'barking' => context.l10n.addDogFocusBarking,
    'anxiety' => context.l10n.addDogFocusAnxiety,
    'obedience' => context.l10n.addDogFocusObedience,
    _ => context.l10n.myDogsTrainingPlan,
  };
}
