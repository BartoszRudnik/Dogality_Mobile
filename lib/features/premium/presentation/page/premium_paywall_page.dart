import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/screen/premium_paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PremiumPaywallPage extends StatelessWidget {
  const PremiumPaywallPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PremiumCubit>(
      create: (context) => sl<PremiumCubit>()..load().ignore(),
      child: const PremiumPaywallScreen(),
    );
  }
}
