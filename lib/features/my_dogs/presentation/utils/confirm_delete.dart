import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> confirmDelete(BuildContext context, DogProfile dog) async {
  final cubit = context.read<DogProfileCubit>();

  await showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Remove ${dog.name}?'),
      content: const Text(
        'This will remove the profile. Saved breeds are not affected.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            final reason = await ScaffoldMessenger.of(context)
                .showSnackBar(
                  SnackBar(
                    content: Text('${dog.name} will be removed in 5 seconds.'),
                    duration: const Duration(seconds: 5),
                    action: SnackBarAction(
                      label: 'UNDO',
                      onPressed: () {},
                    ),
                  ),
                )
                .closed;

            if (reason != SnackBarClosedReason.action) {
              await cubit.deleteDog(dog.userId, dog.id);
            }
          },
          child: const Text(
            'Remove',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
}
