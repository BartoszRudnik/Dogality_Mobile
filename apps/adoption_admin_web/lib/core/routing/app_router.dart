import 'dart:async';

import 'package:adoption_admin_web/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/create_offer_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/edit_offer_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/offer_detail_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/offers_list_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/offers_photo_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/panel/presentation/pages/shell_page.dart';

GoRouter buildAppRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) {
      final authState = authCubit.state;
      final isLoggingIn = state.matchedLocation == '/login';
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final isChecking = authState.status == AuthStatus.initial || authState.status == AuthStatus.loading;

      if (isChecking) return null;

      if (!isAuthenticated && !isLoggingIn) return '/login';
      if (isAuthenticated && isLoggingIn) return '/offers';

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellPage(child: child),
        routes: [
          GoRoute(
            path: '/offers',
            builder: (context, state) => const OffersListPage(),
          ),
          GoRoute(
            path: '/offers/new',
            builder: (context, state) => const CreateOfferPage(),
          ),
          GoRoute(
            path: '/offers/:offerId/photos',
            builder: (context, state) {
              final offerId = state.pathParameters['offerId'];
              final shelterId = state.uri.queryParameters['shelterId'];

              if (offerId == null || offerId.isEmpty) {
                return const _RouteParamErrorPage(
                  title: 'Missing offer ID',
                  message: 'The photo upload page could not be opened because the offer ID is missing.',
                );
              }

              if (shelterId == null || shelterId.isEmpty) {
                return const _RouteParamErrorPage(
                  title: 'Missing shelter ID',
                  message: 'The photo upload page requires a shelter ID in the URL.',
                );
              }

              return OfferPhotosPage(
                offerId: offerId,
                shelterId: shelterId,
              );
            },
          ),
          GoRoute(
            path: '/offers/:offerId',
            builder: (context, state) {
              final offerId = state.pathParameters['offerId'];

              if (offerId == null || offerId.isEmpty) {
                return const _RouteParamErrorPage(
                  title: 'Missing offer ID',
                  message: 'The offer details page could not be opened because the offer ID is missing.',
                );
              }

              return OfferDetailPage(offerId: offerId);
            },
          ),
          GoRoute(
            path: '/offers/:offerId/edit',
            builder: (context, state) {
              final offerId = state.pathParameters['offerId'];

              if (offerId == null || offerId.isEmpty) {
                return const _RouteParamErrorPage(
                  title: 'Missing offer ID',
                  message: 'The offer edit page could not be opened because the offer ID is missing.',
                );
              }

              return EditOfferPage(offerId: offerId);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => _RouterErrorPage(state: state),
  );
}

class _RouterErrorPage extends StatelessWidget {
  const _RouterErrorPage({required this.state});

  final GoRouterState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 40,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Unable to open this page',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'The requested route does not exist or is missing required parameters.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                SelectableText(
                  state.uri.toString(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (state.error != null) ...[
                  const SizedBox(height: 12),
                  SelectableText(
                    state.error.toString(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.go('/login'),
                      icon: const Icon(Icons.login),
                      label: const Text('Go to login'),
                    ),
                    FilledButton.icon(
                      onPressed: () => context.go('/offers'),
                      icon: const Icon(Icons.list_alt),
                      label: const Text('Go to offers'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteParamErrorPage extends StatelessWidget {
  const _RouteParamErrorPage({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.link_off_rounded,
                  size: 40,
                  color: colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => context.go('/offers'),
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Go to offers'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (_) => notifyListeners(),
        );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
