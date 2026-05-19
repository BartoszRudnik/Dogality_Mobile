import 'package:dogality/features/my_dogs/presentation/utils/open_add_dog_sheet.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class MyDogsHeader extends StatelessWidget {
  const MyDogsHeader({
    super.key,
    this.showAddButton = true,
  });

  final bool showAddButton;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'My Dogs',
          ),
          if (showAddButton)
            GestureDetector(
              onTap: () => openAddDogSheet(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
