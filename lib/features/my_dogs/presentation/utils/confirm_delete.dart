import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> confirmDelete(BuildContext context, DogProfile dog) async {
  final cubit = context.read<DogProfileCubit>();
  final l10n = context.l10n;

  await showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.myDogsRemoveTitle(dog.name)),
      content: Text(l10n.myDogsRemoveDescription),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            final reason = await ScaffoldMessenger.of(context)
                .showSnackBar(
                  SnackBar(
                    content: Text(l10n.myDogsRemovedInSeconds(dog.name)),
                    duration: const Duration(seconds: 5),
                    action: SnackBarAction(
                      label: l10n.myDogsUndo,
                      onPressed: () {},
                    ),
                  ),
                )
                .closed;

            if (reason != SnackBarClosedReason.action) {
              await cubit.deleteDog(dog.userId, dog.id);
            }
          },
          child: Text(
            l10n.myDogsRemove,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
}
