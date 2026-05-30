import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/screen/premium_paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> showPremiumPaywall(BuildContext context) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider<PremiumCubit>(
        create: (context) => sl<PremiumCubit>(),
        child: const PremiumPaywallScreen(),
      ),
      fullscreenDialog: true,
    ),
  );
}
