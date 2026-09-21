import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class BreedPickerSheet extends HookWidget {
  const BreedPickerSheet({
    required this.onSelected,
    super.key,
  });

  final void Function(String id, String name) onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final searchController = useTextEditingController();

    final breedsSnapshot = useFuture(
      useMemoized(() => sl<BreedsRepository>().getBreeds()),
    );

    final allBreeds = breedsSnapshot.data ?? [];
    final filtered = useState(<Breed>[]);

    useEffect(
      () {
        if (breedsSnapshot.data != null) {
          filtered.value = breedsSnapshot.data!;
        }
        return null;
      },
      [breedsSnapshot.data],
    );

    useEffect(
      () {
        void onSearch() {
          final q = searchController.text.toLowerCase();
          filtered.value = q.isEmpty
              ? allBreeds
              : allBreeds
                    .where((b) => b.name.toLowerCase().contains(q))
                    .toList();
        }

        searchController.addListener(onSearch);
        return () => searchController.removeListener(onSearch);
      },
      [searchController, allBreeds],
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: context.l10n.breedPickerSearch,
                  hintStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: ValueListenableBuilder(
                    valueListenable: searchController,
                    builder: (_, value, _) => value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: searchController.clear,
                          )
                        : const SizedBox.shrink(),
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
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.pets_outlined)),
                title: Text(context.l10n.breedPickerMixed),
                subtitle: Text(context.l10n.breedPickerMixedDescription),
                onTap: () {
                  Navigator.pop(context);
                  onSelected('mixed_unknown', context.l10n.breedPickerMixed);
                },
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: filtered.value.isEmpty
                  ? _EmptySearch(
                      query: searchController.text,
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: filtered.value.length,
                      itemBuilder: (_, index) {
                        final breed = filtered.value[index];

                        return Material(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: DogImage(
                                  imageUrl: breed.imageUrlEndpoint,
                                  width: 64,
                                  fit: BoxFit.fill,
                                ),
                              ),
                              title: Text(
                                breed.name,
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                onSelected(breed.id, breed.name);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({
    required this.query,
  });

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🔍',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.breedPickerNoResults(query),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
