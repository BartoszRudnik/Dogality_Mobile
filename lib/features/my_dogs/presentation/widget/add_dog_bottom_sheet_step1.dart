import 'package:dogality/features/my_dogs/presentation/widget/breed_picker_sheet.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class AddDogBottomSheetStep1 extends StatelessWidget {
  const AddDogBottomSheetStep1({
    required this.selectedBreedId,
    required this.selectedBreedName,
    required this.nameController,
    required this.formKey,
    required this.onBreedSelected,
    required this.onNext,
    required this.isConsidering,
    required this.lockToConsidering,
    required this.onConsideringChanged,

    super.key,
  });

  final String? selectedBreedId;
  final String? selectedBreedName;
  final TextEditingController nameController;
  final GlobalKey<FormState> formKey;
  final void Function(String id, String name) onBreedSelected;
  final VoidCallback onNext;
  final bool isConsidering;
  final bool lockToConsidering;
  final ValueChanged<bool> onConsideringChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedBreedLabel = selectedBreedId == 'mixed_unknown'
        ? context.l10n.breedPickerMixed
        : selectedBreedName;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.addDogBreed,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              label: selectedBreedLabel == null
                  ? context.l10n.addDogSelectBreed
                  : context.l10n.addDogSelectedBreed(selectedBreedLabel),
              child: GestureDetector(
                onTap: () => _openBreedPicker(context),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedBreedLabel ?? context.l10n.addDogSelectBreed,
                          style: selectedBreedLabel == null
                              ? theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                )
                              : theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.addDogProfilePurpose,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              expandedInsets: EdgeInsets.zero,
              showSelectedIcon: false,
              style: ButtonStyle(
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
                side: WidgetStatePropertyAll(
                  BorderSide(
                    color: theme.colorScheme.outline,
                    width: 1.5,
                  ),
                ),
                textStyle: const WidgetStatePropertyAll(
                  TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(context.l10n.addDogMyDog),
                  icon: const Icon(Icons.pets_outlined),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(context.l10n.addDogConsidering),
                  icon: const Icon(Icons.favorite_border),
                ),
              ],
              selected: {isConsidering},
              onSelectionChanged: lockToConsidering
                  ? null
                  : (value) => onConsideringChanged(value.first),
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.addDogName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                hintText: context.l10n.addDogExampleName,
                hintStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? context.l10n.addDogEnterName
                  : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedBreedId != null ? onNext : null,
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
                  '${context.l10n.addDogNext} →',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openBreedPicker(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BreedPickerSheet(
        onSelected: onBreedSelected,
      ),
    );
  }
}
