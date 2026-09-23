import 'dart:async';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/navigation/app_navigator_key.dart';
import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/app_session_sync_service.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:dogality/core/services/update_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/breed_details/presentation/page/breed_details_page.dart';
import 'package:dogality/features/deep_link/presentation/cubit/deep_link_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/page/family_quiz_page.dart';
import 'package:dogality/features/home/presentation/page/force_update_page.dart';
import 'package:dogality/features/home/presentation/page/main_wrapper_page.dart';
import 'package:dogality/features/locale/domain/app_locale.dart';
import 'package:dogality/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:dogality/features/network_access/domain/entities/network_access_status.dart';
import 'package:dogality/features/network_access/presentation/cubit/network_access_cubit.dart';
import 'package:dogality/features/onboarding/presentation/page/onboarding_page.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/theme/presentation/constants/app_theme.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DogalityApp extends StatelessWidget {
  const DogalityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (context) => sl<ThemeCubit>(),
        ),
        BlocProvider<LocaleCubit>(
          create: (context) =>
              sl<LocaleCubit>()
                ..updateEnabledLocales(sl<UpdateService>().enabledAppLocales),
        ),
        BlocProvider<AuthCubit>(
          create: (context) => sl<AuthCubit>(),
        ),
        BlocProvider<NetworkAccessCubit>(
          create: (context) => sl<NetworkAccessCubit>(),
        ),
        BlocProvider<DeepLinkCubit>(
          create: (context) => sl<DeepLinkCubit>(),
        ),
        BlocProvider<PremiumCubit>(
          create: (_) => sl<PremiumCubit>(),
        ),
      ],
      child: const DogalityAppContent(),
    );
  }
}

class DogalityAppContent extends HookWidget {
  const DogalityAppContent({super.key});

  @override
  Widget build(BuildContext context) {
    final seenOnboarding = useState(sl<StorageService>().isOnboardingSeen);
    final onboardingDestination = useState(0);
    final updateService = sl<UpdateService>();
    final pendingFamilyQuizInviteCode = useState<String?>(null);
    final localeCubit = context.watch<LocaleCubit>();

    final isUpdateRequired = useState(false);

    Future<void> openFamilyQuizInviteFlow(String sessionCode) async {
      await appNavigatorKey.currentState?.push<void>(
        MaterialPageRoute(
          builder: (_) => FamilyQuizPage(
            prefilledSessionCode: sessionCode,
            autoOpenJoinDialog: true,
          ),
          settings: const RouteSettings(name: 'FamilyQuizPage'),
        ),
      );
    }

    useEffect(
      () {
        final authStatus = context.read<AuthCubit>().state.status;
        final sessionCode = pendingFamilyQuizInviteCode.value;

        if (authStatus == AuthStatus.authenticated &&
            sessionCode != null &&
            sessionCode.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            pendingFamilyQuizInviteCode.value = null;

            await openFamilyQuizInviteFlow(sessionCode);

            if (context.mounted) {
              context.read<DeepLinkCubit>().reset();
            }
          });
        }

        return null;
      },
      [
        context.watch<AuthCubit>().state.status,
        pendingFamilyQuizInviteCode.value,
      ],
    );

    useEffect(
      () {
        unawaited(sl<AppSessionSyncService>().sync());
        // Firebase Remote Config keeps the last activated values locally. Use
        // them before a network fetch so a locale that was remotely disabled
        // cannot briefly be selected while the app starts offline.
        context.read<LocaleCubit>().updateEnabledLocales(
          updateService.enabledAppLocales,
        );
        unawaited(
          updateService.isUpdateRequired().then((required) {
            if (context.mounted) {
              isUpdateRequired.value = required;
              context.read<LocaleCubit>().updateEnabledLocales(
                updateService.enabledAppLocales,
              );
            }
          }),
        );

        return null;
      },
      [updateService],
    );

    useEffect(
      () {
        sl<AnalyticsService>()
            .setAppLanguage(localeCubit.contentLanguageCode)
            .ignore();
        return null;
      },
      [localeCubit.state.selectedLocale, localeCubit.state.enabledLocales],
    );

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeModeState) {
        return BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, localeState) {
            final supportedAppLocales = {
              ...localeState.enabledLocales,
              AppLocale.fallback,
            }.map((item) => item.locale).toList(growable: false);
            return GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: MaterialApp(
                title: 'Dogality',
                navigatorKey: appNavigatorKey,
                debugShowCheckedModeBanner: false,
                locale: localeState.effectiveSelectedLocale?.locale,
                supportedLocales: supportedAppLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                localeResolutionCallback: (deviceLocale, supportedLocales) {
                  if (deviceLocale != null) {
                    for (final supportedLocale in supportedLocales) {
                      if (supportedLocale.languageCode ==
                          deviceLocale.languageCode) {
                        return supportedLocale;
                      }
                    }
                  }
                  return AppLocale.fallback.locale;
                },
                navigatorObservers: [
                  FirebaseAnalyticsObserver(
                    analytics: FirebaseAnalytics.instance,
                  ),
                ],
                themeMode: themeModeState,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                home: MultiBlocListener(
                  listeners: [
                    BlocListener<NetworkAccessCubit, NetworkAccessStatus>(
                      listenWhen: (previous, current) =>
                          !(previous == NetworkAccessStatus.initial &&
                              current == NetworkAccessStatus.connected),
                      listener: (context, state) {
                        if (state == NetworkAccessStatus.disconnected) {
                          ScaffoldMessenger.of(context).clearMaterialBanners();

                          ScaffoldMessenger.of(context).showMaterialBanner(
                            MaterialBanner(
                              padding: const EdgeInsets.all(10),
                              content: Text(
                                context.l10n.noInternetConnection,
                                style: const TextStyle(color: Colors.white),
                              ),
                              leading: const Icon(
                                Icons.wifi_off,
                                color: Colors.white,
                              ),
                              backgroundColor: Colors.red.shade700,
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).hideCurrentMaterialBanner();
                                  },
                                  child: Text(
                                    context.l10n.hide,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else if (state == NetworkAccessStatus.connected) {
                          unawaited(sl<AppSessionSyncService>().sync());
                          ScaffoldMessenger.of(
                            context,
                          ).hideCurrentMaterialBanner();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(context.l10n.connectionRestored),
                                ],
                              ),
                              backgroundColor: Colors.green,
                              behavior: SnackBarBehavior.fixed,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                    BlocListener<DeepLinkCubit, DeepLinkState>(
                      listener: (context, state) async {
                        final deepLinkCubit = context.read<DeepLinkCubit>();

                        if (state is DeepLinkBreedDetected) {
                          await appNavigatorKey.currentState?.push<void>(
                            MaterialPageRoute(
                              builder: (_) => BreedDetailsPage(
                                breed: state.breed,
                                matchPercentage: 0,
                              ),
                              settings: const RouteSettings(
                                name: 'BreedDetailsPage',
                              ),
                            ),
                          );

                          deepLinkCubit.reset();
                        } else if (state is DeepLinkFamilyQuizInviteDetected) {
                          final isAuthenticated =
                              context.read<AuthCubit>().state.status ==
                              AuthStatus.authenticated;

                          if (isAuthenticated) {
                            await openFamilyQuizInviteFlow(state.sessionCode);
                            deepLinkCubit.reset();
                          } else {
                            pendingFamilyQuizInviteCode.value =
                                state.sessionCode;

                            await appNavigatorKey.currentState?.push<void>(
                              MaterialPageRoute(
                                builder: (_) => const LoginPage(),
                                settings: const RouteSettings(
                                  name: 'LoginPage',
                                ),
                              ),
                            );
                          }
                        } else if (state is DeepLinkError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                localizedErrorMessage(context, state.message),
                              ),
                            ),
                          );

                          deepLinkCubit.reset();
                        }
                      },
                    ),
                  ],
                  child: isUpdateRequired.value
                      ? const ForceUpdatePage()
                      : seenOnboarding.value
                      ? MainWrapperPage(
                          initialIndex: onboardingDestination.value,
                        )
                      : OnboardingPage(
                          seenOnboarding: seenOnboarding,
                          onExploreBreeds: () =>
                              onboardingDestination.value = 1,
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
