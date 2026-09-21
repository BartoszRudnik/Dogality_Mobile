import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_details_cubit.dart';
import 'package:dogality/features/adoption/presentation/widgets/adoption_details_loaded_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdoptionDetailsScreen extends StatelessWidget {
  const AdoptionDetailsScreen({
    required this.offerId,
    this.heroTag,
    super.key,
  });

  final String offerId;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdoptionDetailsCubit, AdoptionDetailsState>(
      builder: (context, state) {
        if (state is AdoptionDetailsLoading ||
            state is AdoptionDetailsInitial) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (state is AdoptionDetailsError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(localizedErrorMessage(context, state.message)),
            ),
          );
        }
        if (state is AdoptionDetailsLoaded) {
          return AdoptionDetailsLoadedView(
            offer: state.offer,
            heroTag: heroTag,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
