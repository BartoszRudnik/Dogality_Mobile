import 'dart:async';

import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> confirmDelete(BuildContext context, DogProfile dog) async {
  final cubit = context.read<DogProfileCubit>();
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(l10n.myDogsRemoveTitle(dog.name)),
      content: Text(l10n.myDogsRemoveDescription),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(dialogContext);
            final undo = Completer<bool>();
            // SnackBars with an action may persist indefinitely (especially
            // with accessibility enabled). Their closed future is not a clock.
            final timer = Timer(const Duration(seconds: 5), () {
              if (!undo.isCompleted) undo.complete(false);
            });
            final controller = messenger.showSnackBar(
              SnackBar(
                content: Text(l10n.myDogsRemovedInSeconds(dog.name)),
                duration: const Duration(seconds: 5),
                action: SnackBarAction(
                  label: l10n.myDogsUndo,
                  onPressed: () {
                    if (!undo.isCompleted) undo.complete(true);
                  },
                ),
              ),
            );
            final cancelled = await undo.future;
            timer.cancel();
            controller.close();
            if (cancelled || cubit.isClosed) return;
            final deleted = await cubit.deleteDog(dog.userId, dog.id);
            if (!deleted && messenger.mounted) {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.myDogsDeleteFailed)),
              );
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
