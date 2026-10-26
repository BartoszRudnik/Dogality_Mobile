import 'dart:convert';
import 'dart:io';

import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/my_dogs/data/datasource/dog_save_request_store.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/add_dog_bottom_sheet_step1.dart';
import 'package:dogality/features/my_dogs/presentation/widget/add_dog_bottom_sheet_step2.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/page/premium_paywall_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:image_picker/image_picker.dart';

class AddDogBottomSheet extends HookWidget {
  const AddDogBottomSheet({
    super.key,
    this.prefilledBreedId,
    this.prefilledBreedName,
    this.existingDog,
    this.initialIsConsidering = false,
    this.lockToConsidering = false,
  });

  final String? prefilledBreedId;
  final String? prefilledBreedName;
  final DogProfile? existingDog;
  final bool initialIsConsidering;
  final bool lockToConsidering;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final nameController = useTextEditingController(
      text: existingDog?.name ?? '',
    );
    final formKey = useMemoized(GlobalKey<FormState>.new);
    const saveRequestStore = DogSaveRequestStore();

    final step = useState(1);
    final selectedBreedId = useState<String?>(
      prefilledBreedId ?? existingDog?.breedId,
    );
    final selectedBreedName = useState<String?>(
      prefilledBreedName ?? existingDog?.breedName,
    );
    final languageCode = Localizations.localeOf(context).languageCode;
    final localizedBreed = useFuture(
      useMemoized(
        () => selectedBreedId.value == null
            ? Future<Breed?>.value()
            : sl<BreedsRepository>().getBreedById(selectedBreedId.value!),
        [selectedBreedId.value, languageCode],
      ),
      preserveState: false,
    );
    final displayedBreedName = selectedBreedId.value == 'mixed_unknown'
        ? context.l10n.breedPickerMixed
        : localizedBreed.data?.name ?? selectedBreedName.value;
    final birthDate = useState<DateTime?>(existingDog?.birthDate);
    final approximateAge = useState<String?>(existingDog?.approximateAge);
    final useExactBirthDate = useState(existingDog?.birthDate != null);
    final isAgeSkipped = useState(false);
    final photo = useState<File?>(null);
    final isSaving = useState(false);
    final isConsidering = useState(
      existingDog?.isConsidering ?? initialIsConsidering,
    );
    final trainingFocus = useState<String?>(existingDog?.trainingFocus);
    final ownerExperience = useState<String?>(existingDog?.ownerExperience);
    final dailyTrainingMinutes = useState<int?>(
      existingDog?.dailyTrainingMinutes,
    );
    final homeEnvironment = useState<String?>(existingDog?.homeEnvironment);
    final saveError = useState<String?>(null);
    final requiresPremium = useState(false);

    Future<void> pickPhoto(ImageSource source) async {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );

      if (image != null) photo.value = File(image.path);
    }

    Future<void> pickDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
        helpText: context.l10n.addDogBirthDate,
      );
      if (picked != null) {
        birthDate.value = picked;
        approximateAge.value = null;
        useExactBirthDate.value = true;
        isAgeSkipped.value = false;
      }
    }

    Future<void> save() async {
      final navigator = Navigator.of(context);
      final userId = context.read<AuthCubit>().state.user.id;
      final dogProfileCubit = context.read<DogProfileCubit>();

      if (trainingFocus.value == null) {
        saveError.value = context.l10n.addDogFocusRequired;
        return;
      }

      final fingerprint = jsonEncode([
        existingDog?.id,
        selectedBreedId.value,
        displayedBreedName,
        nameController.text.trim(),
        birthDate.value?.millisecondsSinceEpoch,
        approximateAge.value,
        trainingFocus.value,
        isConsidering.value,
        ownerExperience.value,
        dailyTrainingMinutes.value,
        homeEnvironment.value,
      ]);
      isSaving.value = true;
      saveError.value = null;
      requiresPremium.value = false;
      try {
        final requestId = await saveRequestStore.requestIdFor(
          userId: userId,
          dogId: existingDog?.id,
          fingerprint: fingerprint,
        );
        final didSave = await dogProfileCubit.saveDog(
          requestId: requestId,
          userId: userId,
          breedId: selectedBreedId.value!,
          breedName: displayedBreedName!,
          name: nameController.text.trim(),
          birthDate: birthDate.value,
          approximateAge: approximateAge.value,
          photo: photo.value,
          trainingFocus: trainingFocus.value,
          isConsidering: isConsidering.value,
          ownerExperience: ownerExperience.value,
          dailyTrainingMinutes: dailyTrainingMinutes.value,
          homeEnvironment: homeEnvironment.value,
          existingDog: existingDog,
        );
        if (didSave) {
          try {
            await saveRequestStore.clear(
              userId: userId,
              dogId: existingDog?.id,
              requestId: requestId,
            );
          } on Exception catch (_) {
            // The profile is saved; a stale retry key is safer than reopening
            // the sheet and suggesting that the operation failed.
          }
          if (context.mounted) navigator.pop();
        }
        if (!didSave && context.mounted) {
          final state = context.read<DogProfileCubit>().state;
          requiresPremium.value =
              state is DogProfileError && state.requiresPremium;
          if (requiresPremium.value) {
            final hasLocalPremium = context
                .read<PremiumCubit>()
                .state
                .hasAccess;
            saveError.value = hasLocalPremium
                ? context.l10n.paywallPurchaseConfirming
                : context.l10n.myDogsAdditionalProfileDescription;
          } else {
            saveError.value = context.l10n.addDogSaveFailed;
          }
        }
      } on Exception catch (_) {
        if (context.mounted) {
          saveError.value = context.l10n.addDogSaveFailed;
        }
      } finally {
        isSaving.value = false;
      }
    }

    void onNextStep() {
      if (formKey.currentState?.validate() != true) return;
      if (selectedBreedId.value == null) return;

      step.value = 2;
    }

    const showStepIndicator = true;
    final isStep1 = step.value == 1;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 720,
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text(
                      existingDog == null
                          ? context.l10n.addDogTitle
                          : context.l10n.addDogEdit(existingDog!.name),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (showStepIndicator)
                      Text(
                        context.l10n.addDogStepProgress(step.value),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) => SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.1, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                ),
                child: isStep1
                    ? AddDogBottomSheetStep1(
                        key: const ValueKey(1),
                        selectedBreedId: selectedBreedId.value,
                        selectedBreedName: displayedBreedName,
                        nameController: nameController,
                        formKey: formKey,
                        onBreedSelected: (id, name) {
                          selectedBreedId.value = id;
                          selectedBreedName.value = name;
                        },
                        isConsidering: isConsidering.value,
                        lockToConsidering: lockToConsidering,
                        onConsideringChanged: (value) =>
                            isConsidering.value = value,
                        onNext: onNextStep,
                      )
                    : AddDogBottomSheetStep2(
                        key: const ValueKey(2),
                        photo: photo.value,
                        birthDate: birthDate.value,
                        approximateAge: approximateAge.value,
                        useExactBirthDate: useExactBirthDate.value,
                        isAgeSkipped: isAgeSkipped.value,
                        isSaving: isSaving.value,
                        photoUrl: existingDog?.photoUrl,
                        trainingFocus: trainingFocus.value,
                        focusError:
                            saveError.value == context.l10n.addDogFocusRequired,
                        ownerExperience: ownerExperience.value,
                        dailyTrainingMinutes: dailyTrainingMinutes.value,
                        homeEnvironment: homeEnvironment.value,
                        saveError: saveError.value,
                        requiresPremium:
                            requiresPremium.value &&
                            !context.read<PremiumCubit>().state.hasAccess,
                        onUnlockPremium: () async {
                          final confirmingMessage =
                              context.l10n.paywallPurchaseConfirming;
                          final result = await Navigator.of(context).push<bool>(
                            MaterialPageRoute<bool>(
                              builder: (_) => const PremiumPaywallPage(
                                source: 'add_another_dog',
                              ),
                            ),
                          );
                          if (result == true && context.mounted) {
                            await context.read<PremiumCubit>().load();
                            saveError.value = confirmingMessage;
                            requiresPremium.value = false;
                          }
                        },
                        onPickPhoto: () async {
                          final source =
                              await showModalBottomSheet<ImageSource>(
                                context: context,
                                builder: (sheetContext) => Material(
                                  color: Theme.of(
                                    sheetContext,
                                  ).colorScheme.surface,
                                  child: SafeArea(
                                    child: Wrap(
                                      children: [
                                        ListTile(
                                          leading: const Icon(
                                            Icons.camera_alt_outlined,
                                          ),
                                          title: Text(
                                            sheetContext.l10n.addDogTakePhoto,
                                          ),
                                          onTap: () => Navigator.pop(
                                            sheetContext,
                                            ImageSource.camera,
                                          ),
                                        ),
                                        ListTile(
                                          leading: const Icon(
                                            Icons.photo_library_outlined,
                                          ),
                                          title: Text(
                                            sheetContext.l10n.addDogChoosePhoto,
                                          ),
                                          onTap: () => Navigator.pop(
                                            sheetContext,
                                            ImageSource.gallery,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                          if (source != null) await pickPhoto(source);
                        },
                        onPickDate: pickDate,
                        onUseExactBirthDate: () {
                          useExactBirthDate.value = true;
                          approximateAge.value = null;
                          isAgeSkipped.value = false;
                        },
                        onUseApproximateAge: () {
                          useExactBirthDate.value = false;
                          birthDate.value = null;
                          isAgeSkipped.value = false;
                        },
                        onSkipAge: () {
                          birthDate.value = null;
                          approximateAge.value = null;
                          isAgeSkipped.value = true;
                        },
                        onAddAge: () {
                          isAgeSkipped.value = false;
                          useExactBirthDate.value = false;
                        },
                        onApproximateAgeChanged: (value) {
                          approximateAge.value = value;
                          if (value != null) {
                            birthDate.value = null;
                            useExactBirthDate.value = false;
                            isAgeSkipped.value = false;
                          }
                        },
                        onFocusChanged: (value) {
                          trainingFocus.value = value;
                          if (value != null) saveError.value = null;
                        },
                        onOwnerExperienceChanged: (value) =>
                            ownerExperience.value = value,
                        onDailyTrainingMinutesChanged: (value) =>
                            dailyTrainingMinutes.value = value,
                        onHomeEnvironmentChanged: (value) =>
                            homeEnvironment.value = value,
                        onBack: () => step.value = 1,
                        onSave: save,
                      ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
