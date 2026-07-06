import 'package:adoption_admin_web/features/offers/presentation/page/create_offer_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/edit_offer_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/offer_detail_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/offers_list_page.dart';
import 'package:adoption_admin_web/features/offers/presentation/page/offers_photo_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/panel/presentation/pages/shell_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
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
            final offerId = state.pathParameters['offerId']!;
            final shelterId = state.uri.queryParameters['shelterId']!;

            return OfferPhotosPage(
              offerId: offerId,
              shelterId: shelterId,
            );
          },
        ),
        GoRoute(
          path: '/offers/:offerId',
          builder: (context, state) {
            final offerId = state.pathParameters['offerId']!;
            return OfferDetailPage(offerId: offerId);
          },
        ),
        GoRoute(
          path: '/offers/:offerId/edit',
          builder: (context, state) {
            final offerId = state.pathParameters['offerId']!;
            return EditOfferPage(offerId: offerId);
          },
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Route not found: ${state.uri}'),
    ),
  ),
);
