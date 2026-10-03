import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/utils/confirm_delete.dart';
import 'package:dogality/features/my_dogs/presentation/utils/open_add_dog_sheet.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DogProfileCardMenu extends StatelessWidget {
  const DogProfileCardMenu({
    required this.dog,
    this.iconColor,
    super.key,
  });

  final DogProfile dog;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DogProfileCubit, DogProfileState>(
      builder: (context, state) {
        final deleting =
            state is DogProfileDeleting && state.deletingDogId == dog.id;
        return PopupMenuButton<String>(
          enabled: state is! DogProfileDeleting && state is! DogProfileSaving,
          icon: deleting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: iconColor ?? AppColors.primary,
                  ),
                )
              : Icon(
                  Icons.more_vert,
                  color: iconColor ?? AppColors.primary,
                ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) async {
            switch (value) {
              case 'delete':
                await confirmDelete(context, dog);
              case 'edit':
                await openAddDogSheet(context, dog: dog);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(context.l10n.myDogsEditProfile),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(
                  context.l10n.myDogsRemove,
                  style: const TextStyle(color: Colors.red),
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        );
      },
    );
  }
}
