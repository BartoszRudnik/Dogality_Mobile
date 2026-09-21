import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_list_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdoptionErrorView extends StatelessWidget {
  const AdoptionErrorView({
    required this.message,
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              localizedErrorMessage(context, message),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<AdoptionListCubit>().refresh(),
              child: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
