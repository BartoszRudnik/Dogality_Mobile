import 'dart:io';

import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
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
            label: 'Add or change dog photo',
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
                              'Add photo',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '(optional)',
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
              'Your first 7-day focus',
              errorText: focusError
                  ? 'Choose the goal you want to work on first.'
                  : null,
            ),
            items: const [
              DropdownMenuItem(
                value: 'leash',
                child: Text('Walking nicely on leash'),
              ),
              DropdownMenuItem(value: 'recall', child: Text('Reliable recall')),
              DropdownMenuItem(
                value: 'barking',
                child: Text('Less barking / calmer home'),
              ),
              DropdownMenuItem(
                value: 'anxiety',
                child: Text('Confidence and calm'),
              ),
              DropdownMenuItem(
                value: 'obedience',
                child: Text('Focus and impulse control'),
              ),
            ],
            onChanged: isSaving ? null : onFocusChanged,
          ),
          const SizedBox(height: 8),
          Text(
            'We will put this plan first and adjust it as you progress.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: ownerExperience,
                  isExpanded: true,
                  decoration: trainingFieldDecoration('Experience'),
                  items: const [
                    DropdownMenuItem(
                      value: 'new',
                      child: Text('New', overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'some',
                      child: Text('Some', overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'confident',
                      child: Text('Confident', overflow: TextOverflow.ellipsis),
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
                  decoration: trainingFieldDecoration('Time / day'),
                  items: const [
                    DropdownMenuItem(value: 5, child: Text('5 min')),
                    DropdownMenuItem(value: 10, child: Text('10 min')),
                    DropdownMenuItem(value: 15, child: Text('15 min')),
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
            decoration: trainingFieldDecoration('Your environment'),
            items: const [
              DropdownMenuItem(
                value: 'apartment',
                child: Text('Apartment / city'),
              ),
              DropdownMenuItem(value: 'house', child: Text('House / garden')),
              DropdownMenuItem(value: 'mixed', child: Text('A bit of both')),
            ],
            onChanged: isSaving ? null : onHomeEnvironmentChanged,
          ),
          const SizedBox(height: 20),
          if (saveError != null && !focusError) ...[
            Text(saveError!, style: const TextStyle(color: AppColors.error)),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  isAgeSkipped ? 'Age not added' : 'How old is your dog?',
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
                child: Text(isAgeSkipped ? 'Add age' : 'Skip for now'),
              ),
            ],
          ),
          if (isAgeSkipped)
            Text(
              'You can add this later from Edit profile.',
              style: theme.textTheme.bodySmall,
            ),
          if (!isAgeSkipped) ...[
            const SizedBox(height: 4),
            Text(
              'Optional — this helps tailor the routine.',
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
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.tune_outlined),
                    label: Text('Estimate age'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.cake_outlined),
                    label: Text('Exact date'),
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
                    ? 'Select date of birth'
                    : 'Selected date of birth: ${DateFormat.yMMMd(locale).format(birthDate!)}',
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
                                : 'Select date of birth',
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
                decoration: trainingFieldDecoration('Approximate age'),
                hint: const Text('Select an age range'),
                items: const [
                  DropdownMenuItem(
                    value: 'puppy',
                    child: Text('Puppy · under 1 year'),
                  ),
                  DropdownMenuItem(
                    value: 'young',
                    child: Text('Young adult · 1–3 years'),
                  ),
                  DropdownMenuItem(
                    value: 'adult',
                    child: Text('Adult · 4–7 years'),
                  ),
                  DropdownMenuItem(
                    value: 'senior',
                    child: Text('Senior · 8+ years'),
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
              label: const Text('Back'),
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
                  'Save',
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
