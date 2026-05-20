import 'dart:io';

import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/add_dog_bottom_sheet_step1.dart';
import 'package:dogality/features/my_dogs/presentation/widget/add_dog_bottom_sheet_step2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:image_picker/image_picker.dart';

class AddDogBottomSheet extends HookWidget {
  const AddDogBottomSheet({
    super.key,
    this.prefilledBreedId,
    this.prefilledBreedName,
  });

  final String? prefilledBreedId;
  final String? prefilledBreedName;

  @override
  Widget build(BuildContext context) {
    final nameController = useTextEditingController();
    final formKey = useMemoized(GlobalKey<FormState>.new);

    final step = useState(1);
    final selectedBreedId = useState<String?>(prefilledBreedId);
    final selectedBreedName = useState<String?>(prefilledBreedName);
    final birthDate = useState<DateTime?>(null);
    final photo = useState<File?>(null);
    final isSaving = useState(false);

    final isPrefilled = prefilledBreedId != null;

    Future<void> pickPhoto() async {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );

      if (image != null) photo.value = File(image.path);
    }

    Future<void> pickDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now().subtract(const Duration(days: 365)),
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
        helpText: "Dog's birth date",
      );
      if (picked != null) birthDate.value = picked;
    }

    Future<void> save() async {
      if (formKey.currentState?.validate() != true) return;

      final userId = context.read<AuthCubit>().state.user.id;

      isSaving.value = true;

      final success = await context.read<DogProfileCubit>().saveDog(
        userId: userId,
        breedId: selectedBreedId.value!,
        breedName: selectedBreedName.value!,
        name: nameController.text.trim(),
        birthDate: birthDate.value,
        photo: photo.value,
      );

      isSaving.value = false;
      if (success && context.mounted) Navigator.pop(context);
    }

    void onNextStep() {
      if (formKey.currentState?.validate() != true) return;
      if (selectedBreedId.value == null) return;

      step.value = 2;
    }

    final showStepIndicator = !isPrefilled;
    final isStep1 = step.value == 1 && !isPrefilled;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add your dog',
                  ),
                  if (showStepIndicator)
                    Text(
                      'Step ${step.value} of 2',
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: isStep1
                  ? AddDogBottomSheetStep1(
                      key: const ValueKey(1),
                      selectedBreedId: selectedBreedId.value,
                      selectedBreedName: selectedBreedName.value,
                      nameController: nameController,
                      formKey: formKey,
                      onBreedSelected: (id, name) {
                        selectedBreedId.value = id;
                        selectedBreedName.value = name;
                      },
                      onNext: onNextStep,
                    )
                  : AddDogBottomSheetStep2(
                      key: const ValueKey(2),
                      photo: photo.value,
                      birthDate: birthDate.value,
                      nameController: isPrefilled ? nameController : null,
                      formKey: isPrefilled ? formKey : null,
                      isSaving: isSaving.value,
                      onPickPhoto: pickPhoto,
                      onPickDate: pickDate,
                      onSkipAndSave: save,
                      onSave: save,
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
