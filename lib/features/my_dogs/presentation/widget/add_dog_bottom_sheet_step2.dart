import 'dart:io';

import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddDogBottomSheetStep2 extends StatelessWidget {
  const AddDogBottomSheetStep2({
    required this.photo,
    required this.birthDate,
    required this.approximateAge,
    required this.useExactBirthDate,
    required this.isAgeSkipped,
    required this.isSaving,
    required this.photoUrl,
    required this.trainingFocus,
    required this.focusError,
    required this.ownerExperience,
    required this.dailyTrainingMinutes,
    required this.homeEnvironment,
    required this.saveError,
    required this.requiresPremium,
    required this.onUnlockPremium,
    required this.onPickPhoto,
    required this.onPickDate,
    required this.onUseExactBirthDate,
    required this.onUseApproximateAge,
    required this.onSkipAge,
    required this.onAddAge,
    required this.onApproximateAgeChanged,
    required this.onFocusChanged,
    required this.onOwnerExperienceChanged,
    required this.onDailyTrainingMinutesChanged,
    required this.onHomeEnvironmentChanged,
    required this.onBack,
    required this.onSave,
    super.key,
  });

  final File? photo;
  final DateTime? birthDate;
  final String? approximateAge;
  final bool useExactBirthDate;
  final bool isAgeSkipped;
  final bool isSaving;
  final String? photoUrl;
  final String? trainingFocus;
  final bool focusError;
  final String? ownerExperience;
  final int? dailyTrainingMinutes;
  final String? homeEnvironment;
  final String? saveError;
  final bool requiresPremium;
  final VoidCallback onUnlockPremium;
  final VoidCallback onPickPhoto;
  final VoidCallback onPickDate;
  final VoidCallback onUseExactBirthDate;
  final VoidCallback onUseApproximateAge;
  final VoidCallback onSkipAge;
  final VoidCallback onAddAge;
  final ValueChanged<String?> onApproximateAgeChanged;
  final ValueChanged<String?> onFocusChanged;
  final ValueChanged<String?> onOwnerExperienceChanged;
  final ValueChanged<int?> onDailyTrainingMinutesChanged;
  final ValueChanged<String?> onHomeEnvironmentChanged;
  final VoidCallback onBack;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    InputDecoration trainingFieldDecoration(
      String label, {
      String? errorText,
    }) => InputDecoration(
      labelText: label,
      errorText: errorText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          Semantics(
            button: true,
            label: l10n.addDogPhotoSemantics,
            child: GestureDetector(
              onTap: onPickPhoto,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: photo != null
                    ? ClipOval(
                        child: Image.file(
                          photo!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : photoUrl != null
                    ? ClipOval(
                        child: Image.network(photoUrl!, fit: BoxFit.cover),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_a_photo_outlined,
                              color: AppColors.primary,
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.addDogAddPhoto,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              l10n.addDogOptional,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            initialValue: trainingFocus,
            decoration: trainingFieldDecoration(
              l10n.addDogFirstFocus,
              errorText: focusError ? l10n.addDogFocusRequired : null,
            ),
            items: [
              DropdownMenuItem(
                value: 'leash',
                child: Text(l10n.addDogFocusLeash),
              ),
              DropdownMenuItem(
                value: 'recall',
                child: Text(l10n.addDogFocusRecall),
              ),
              DropdownMenuItem(
                value: 'barking',
                child: Text(l10n.addDogFocusBarking),
              ),
              DropdownMenuItem(
                value: 'anxiety',
                child: Text(l10n.addDogFocusAnxiety),
              ),
              DropdownMenuItem(
                value: 'obedience',
                child: Text(l10n.addDogFocusObedience),
              ),
            ],
            onChanged: isSaving ? null : onFocusChanged,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addDogFocusDescription,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: ownerExperience,
                  isExpanded: true,
                  decoration: trainingFieldDecoration(l10n.addDogExperience),
                  items: [
                    DropdownMenuItem(
                      value: 'new',
                      child: Text(
                        l10n.addDogExperienceNew,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'some',
                      child: Text(
                        l10n.addDogExperienceSome,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'confident',
                      child: Text(
                        l10n.addDogExperienceConfident,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: isSaving ? null : onOwnerExperienceChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: dailyTrainingMinutes,
                  isExpanded: true,
                  decoration: trainingFieldDecoration(l10n.addDogTimePerDay),
                  items: [
                    DropdownMenuItem(
                      value: 5,
                      child: Text(l10n.addDogMinutes(5)),
                    ),
                    DropdownMenuItem(
                      value: 10,
                      child: Text(l10n.addDogMinutes(10)),
                    ),
                    DropdownMenuItem(
                      value: 15,
                      child: Text(l10n.addDogMinutes(15)),
                    ),
                  ],
                  onChanged: isSaving ? null : onDailyTrainingMinutesChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: homeEnvironment,
            isExpanded: true,
            decoration: trainingFieldDecoration(l10n.addDogEnvironment),
            items: [
              DropdownMenuItem(
                value: 'apartment',
                child: Text(l10n.addDogEnvironmentApartment),
              ),
              DropdownMenuItem(
                value: 'house',
                child: Text(l10n.addDogEnvironmentHouse),
              ),
              DropdownMenuItem(
                value: 'mixed',
                child: Text(l10n.addDogEnvironmentMixed),
              ),
            ],
            onChanged: isSaving ? null : onHomeEnvironmentChanged,
          ),
          const SizedBox(height: 20),
          if (saveError != null && !focusError) ...[
            Text(saveError!, style: const TextStyle(color: AppColors.error)),
            if (requiresPremium)
              TextButton(
                onPressed: onUnlockPremium,
                child: Text(l10n.myDogsAddPremium),
              ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  isAgeSkipped ? l10n.addDogAgeNotAdded : l10n.addDogHowOld,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: isSaving
                    ? null
                    : isAgeSkipped
                    ? onAddAge
                    : onSkipAge,
                child: Text(
                  isAgeSkipped ? l10n.addDogAddAge : l10n.addDogSkipForNow,
                ),
              ),
            ],
          ),
          if (isAgeSkipped)
            Text(
              l10n.addDogAgeLater,
              style: theme.textTheme.bodySmall,
            ),
          if (!isAgeSkipped) ...[
            const SizedBox(height: 4),
            Text(
              l10n.addDogAgeHint,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll(
                    Size.fromHeight(52),
                  ),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppColors.primary
                        : Colors.transparent,
                  ),
                ),
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.tune_outlined),
                    label: Text(l10n.addDogAgeEstimate),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.cake_outlined),
                    label: Text(l10n.addDogAgeExact),
                  ),
                ],
                selected: {useExactBirthDate},
                onSelectionChanged: isSaving
                    ? null
                    : (selection) {
                        if (selection.first) {
                          onUseExactBirthDate();
                        } else {
                          onUseApproximateAge();
                        }
                      },
              ),
            ),
            const SizedBox(height: 16),
            if (useExactBirthDate)
              Semantics(
                button: true,
                label: birthDate == null
                    ? l10n.addDogSelectBirthDate
                    : l10n.addDogSelectedBirthDate(
                        DateFormat.yMMMd(locale).format(birthDate!),
                      ),
                child: GestureDetector(
                  onTap: onPickDate,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            birthDate != null
                                ? DateFormat.yMMMMd(locale).format(birthDate!)
                                : l10n.addDogSelectBirthDate,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: approximateAge,
                isExpanded: true,
                decoration: trainingFieldDecoration(l10n.addDogApproximateAge),
                hint: Text(l10n.addDogAgeRangeHint),
                items: [
                  DropdownMenuItem(
                    value: 'puppy',
                    child: Text(l10n.addDogAgePuppy),
                  ),
                  DropdownMenuItem(
                    value: 'young',
                    child: Text(l10n.addDogAgeYoung),
                  ),
                  DropdownMenuItem(
                    value: 'adult',
                    child: Text(l10n.addDogAgeAdult),
                  ),
                  DropdownMenuItem(
                    value: 'senior',
                    child: Text(l10n.addDogAgeSenior),
                  ),
                ],
                onChanged: isSaving ? null : onApproximateAgeChanged,
              ),
          ],
          const SizedBox(height: 24),
          if (isSaving)
            const CircularProgressIndicator()
          else ...[
            TextButton.icon(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: Text(l10n.addDogBack),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(
                    alpha: 0.2,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  l10n.addDogSave,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
