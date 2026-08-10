import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/add_dog_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> openAddDogSheet(
  BuildContext context, {
  DogProfile? dog,
  bool initialIsConsidering = false,
  bool lockToConsidering = false,
}) async {
  final cubit = context.read<DogProfileCubit>();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: AddDogBottomSheet(
        existingDog: dog,
        initialIsConsidering: initialIsConsidering,
        lockToConsidering: lockToConsidering,
      ),
    ),
  );
}
