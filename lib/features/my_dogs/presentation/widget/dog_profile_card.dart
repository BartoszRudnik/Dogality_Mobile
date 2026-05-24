import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/dog_training/presentation/page/dog_profile_page.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DogProfileCard extends StatelessWidget {
  const DogProfileCard({
    required this.dog,
    super.key,
  });

  final DogProfile dog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () async {
        final navigator = Navigator.of(context);
        final scaffoldMessenger = ScaffoldMessenger.of(context);

        final breed = await sl<BreedsRepository>().getBreedById(
          dog.breedId,
        );

        if (breed != null) {
          await navigator.push(
            MaterialPageRoute<void>(
              builder: (context) => DogProfilePage(
                dog: dog,
                breed: breed,
              ),
            ),
          );
        } else {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('Could not find your breed'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              child: _DogAvatar(
                dog: dog,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dog.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle(dog),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                      ),
                    ),
                    if (dog.matchPercent != null) ...[
                      const SizedBox(height: 8),
                      _MatchBadge(percent: dog.matchPercent!),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _CardMenu(dog: dog),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(DogProfile dog) {
    final age = dog.ageInYears;

    if (age != null) return '${dog.breedName} · $age ${_yearLabel(age)}';

    return dog.breedName;
  }

  String _yearLabel(int age) => age == 1 ? 'year' : 'years';
}

class _DogAvatar extends StatelessWidget {
  const _DogAvatar({
    required this.dog,
  });

  final DogProfile dog;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: dog.photoUrl != null
          ? Image.network(
              dog.photoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _BreedFallback(),
            )
          : dog.breedImageEndpointUrl != null
          ? DogImage(
              imageUrl: dog.breedImageEndpointUrl!,
            )
          : const _BreedFallback(),
    );
  }
}

class _BreedFallback extends StatelessWidget {
  const _BreedFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.secondary,
      child: Icon(
        Icons.pets,
        color: AppColors.primary,
        size: 36,
      ),
    );
  }
}

class _CardMenu extends StatelessWidget {
  const _CardMenu({
    required this.dog,
  });

  final DogProfile dog;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: AppColors.primary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      onSelected: (value) async {
        switch (value) {
          case 'report':
          case 'delete':
            await _confirmDelete(context, dog);
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete_outline, color: Colors.red),
            title: Text('Remove', style: TextStyle(color: Colors.red)),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, DogProfile dog) async {
    final cubit = context.read<DogProfileCubit>();

    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove ${dog.name}?'),
        content: const Text(
          'This will remove the profile. Saved breeds are not affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await cubit.deleteDog(dog.userId, dog.id);
            },
            child: const Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchBadge extends StatelessWidget {
  const _MatchBadge({
    required this.percent,
  });

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$percent% Match',
      ),
    );
  }
}
