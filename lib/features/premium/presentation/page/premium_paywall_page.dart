import 'package:dogality/features/premium/presentation/screen/premium_paywall_screen.dart';
import 'package:flutter/material.dart';

class PremiumPaywallPage extends StatelessWidget {
  const PremiumPaywallPage({
    this.source = 'my_dogs',
    this.dogName,
    this.nextPlanTitle,
    this.nextSessionTitle,
    this.planDays,
    super.key,
  });

  final String source;
  final String? dogName;
  final String? nextPlanTitle;
  final String? nextSessionTitle;
  final int? planDays;

  @override
  Widget build(BuildContext context) {
    return PremiumPaywallScreen(
      source: source,
      dogName: dogName,
      nextPlanTitle: nextPlanTitle,
      nextSessionTitle: nextSessionTitle,
      planDays: planDays,
    );
  }
}
