import 'package:dogality/features/my_dogs/presentation/utils/open_add_dog_sheet.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_header.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class MyDogsEmptyView extends StatelessWidget {
  const MyDogsEmptyView({
    required this.isSaving,
    super.key,
  });

  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const MyDogsHeader(showAddButton: false),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🐾', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  const Text(
                    'Meet your future dog.',

                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Add your current dog or one\nyou're considering.",

                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  if (isSaving)
                    const CircularProgressIndicator()
                  else
                    ElevatedButton.icon(
                      onPressed: () => openAddDogSheet(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add my dog'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
