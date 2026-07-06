import 'package:adoption_admin_web/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

class AdoptionAdminWebApp extends StatelessWidget {
  const AdoptionAdminWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = buildAppRouter(context.read<AuthCubit>());

    return MaterialApp.router(
      title: 'Dogality Shelter Admin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: appRouter,
    );
  }
}
