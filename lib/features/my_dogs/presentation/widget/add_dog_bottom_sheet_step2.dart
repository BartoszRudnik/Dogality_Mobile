import 'dart:io';

import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddDogBottomSheetStep2 extends StatelessWidget {
  const AddDogBottomSheetStep2({
    required this.photo,
    required this.birthDate,
    required this.isSaving,
    required this.onPickPhoto,
    required this.onPickDate,
    required this.onSkipAndSave,
    required this.onSave,
    super.key,
    this.nameController,
    this.formKey,
  });

  final File? photo;
  final DateTime? birthDate;
  final TextEditingController? nameController;
  final GlobalKey<FormState>? formKey;
  final bool isSaving;
  final VoidCallback onPickPhoto;
  final VoidCallback onPickDate;
  final VoidCallback onSkipAndSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          if (nameController != null) ...[
            Form(
              key: formKey,
              child: TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: "Dog's name",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter a name' : null,
              ),
            ),
            const SizedBox(height: 20),
          ],
          GestureDetector(
            onTap: onPickPhoto,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: photo != null
                  ? ClipOval(
                      child: Image.file(photo!, fit: BoxFit.cover),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: AppColors.primary, size: 28),
                        SizedBox(height: 4),
                        Text(
                          'Add photo',
                        ),
                        Text(
                          'optional',
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onPickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cake_outlined,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      birthDate != null ? DateFormat('MMMM yyyy').format(birthDate!) : 'Date of birth (optional)',
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isSaving)
            const CircularProgressIndicator()
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSkipAndSave,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text('Skip & Save'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: photo != null ? onSave : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text('Save with photo'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
