import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_details_cubit.dart';
import 'package:dogality/features/adoption/presentation/screens/adoption_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdoptionDetailsPage extends StatelessWidget {
  const AdoptionDetailsPage({required this.offerId, this.heroTag, super.key});

  final String offerId;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdoptionDetailsCubit>(
      create: (_) => sl<AdoptionDetailsCubit>()..load(offerId).ignore(),
      child: AdoptionDetailsScreen(offerId: offerId, heroTag: heroTag),
    );
  }
}
