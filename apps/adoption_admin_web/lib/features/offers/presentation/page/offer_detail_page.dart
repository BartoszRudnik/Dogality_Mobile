import 'package:adoption_admin_web/core/di/injection_container.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubit/offer_detail_cubit.dart';

class OfferDetailPage extends StatelessWidget {
  const OfferDetailPage({
    super.key,
    required this.offerId,
  });

  final String offerId;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocProvider<OfferDetailCubit>(
      create: (_) => sl()..load(offerId),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: BlocConsumer<OfferDetailCubit, OfferDetailState>(
          listener: (context, state) {
            if (state.status == OfferDetailStatus.deleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Offer deleted successfully.')),
              );
              context.go('/offers');
            } else if (state.status == OfferDetailStatus.failure && (state.errorMessage?.isNotEmpty ?? false)) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          builder: (context, state) {
            if (state.status == OfferDetailStatus.loading || state.status == OfferDetailStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == OfferDetailStatus.failure) {
              return Center(
                child: Text(state.errorMessage ?? 'Failed to load offer'),
              );
            }

            final offer = state.offer;
            if (offer == null) {
              return const Center(child: Text('Offer not found.'));
            }

            final isUpdating = state.status == OfferDetailStatus.updatingPhotos;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: state.status == OfferDetailStatus.deleting ? null : () => context.go('/offers'),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            offer.dogName,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: state.status == OfferDetailStatus.deleting
                              ? null
                              : () => context.go('/offers/${offer.id}/edit'),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: state.status == OfferDetailStatus.deleting
                              ? null
                              : () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogContext) {
                                      return AlertDialog(
                                        title: const Text('Delete offer'),
                                        content: Text(
                                          'Are you sure you want to delete "${offer.dogName}"? This action cannot be undone.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(dialogContext).pop(false),
                                            child: const Text('Cancel'),
                                          ),
                                          FilledButton(
                                            onPressed: () => Navigator.of(dialogContext).pop(true),
                                            style: FilledButton.styleFrom(
                                              backgroundColor: const Color(0xFFDC2626),
                                              foregroundColor: Colors.white,
                                            ),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      );
                                    },
                                  );

                                  if (confirmed == true && context.mounted) {
                                    await context.read<OfferDetailCubit>().deleteOffer(offer.id);
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                          ),
                          icon: state.status == OfferDetailStatus.deleting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.delete_outline),
                          label: Text(
                            state.status == OfferDetailStatus.deleting ? 'Deleting...' : 'Delete',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${offer.city}, ${offer.region} • ${offer.status}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 24,
                      runSpacing: 24,
                      children: [
                        Container(
                          width: 520,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            border: Border.all(color: colorScheme.outline),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dog details',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              _DetailRow(label: 'Breed tags', value: offer.breedTags.join(', ')),
                              _DetailRow(label: 'Age', value: '${offer.ageYears} years, ${offer.ageMonths} months'),
                              _DetailRow(label: 'Size', value: offer.size),
                              _DetailRow(label: 'Sex', value: offer.sex),
                              _DetailRow(label: 'Temperament', value: offer.temperamentTags.join(', ')),
                              _DetailRow(label: 'Created', value: offer.createdAtLabel),
                              _DetailRow(label: 'Updated', value: offer.updatedAtLabel),
                              if ((offer.description ?? '').trim().isNotEmpty)
                                _DetailBlock(label: 'Description', value: offer.description!),
                              if ((offer.healthNotes ?? '').trim().isNotEmpty)
                                _DetailBlock(label: 'Health notes', value: offer.healthNotes!),
                            ],
                          ),
                        ),
                        Container(
                          width: 520,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            border: Border.all(color: colorScheme.outline),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Photo gallery',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const Spacer(),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      final uri = Uri(
                                        path: '/offers/${offer.id}/photos',
                                        queryParameters: {
                                          'shelterId': offer.shelterId,
                                        },
                                      );
                                      context.go(uri.toString());
                                    },
                                    icon: const Icon(Icons.add_photo_alternate_outlined),
                                    label: const Text('Add photos'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              if (offer.photos.isEmpty)
                                const Text('No photos uploaded yet.')
                              else
                                Column(
                                  children: [
                                    if (offer.primaryPhoto != null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Center(
                                          child: CachedNetworkImage(
                                            imageUrl: offer.primaryPhoto!,
                                            height: 260,
                                            width: double.infinity,
                                            fit: BoxFit.contain,
                                            placeholder: (context, url) => Container(
                                              height: 260,
                                              color: colorScheme.surfaceContainerHighest,
                                              child: const Center(child: CircularProgressIndicator()),
                                            ),
                                            errorWidget: (context, url, error) => Container(
                                              height: 260,
                                              color: colorScheme.surfaceContainerHighest,
                                              child: Icon(Icons.pets, color: colorScheme.onSurfaceVariant, size: 40),
                                            ),
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 16),
                                    GridView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: offer.photos.length,
                                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 12,
                                        mainAxisExtent: 260,
                                      ),
                                      itemBuilder: (context, index) {
                                        final photoUrl = offer.photos[index];
                                        final isPrimary = index == 0;

                                        return Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: colorScheme.surface,
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: isPrimary ? colorScheme.primary : colorScheme.outline,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                    borderRadius: BorderRadius.circular(12),
                                                    child: Center(
                                                      child: CachedNetworkImage(
                                                        imageUrl: photoUrl,
                                                        fit: BoxFit.cover,
                                                        placeholder: (context, url) => Container(
                                                          color: colorScheme.surfaceContainerHighest,
                                                          child: const Center(
                                                            child: SizedBox(
                                                              width: 20,
                                                              height: 20,
                                                              child: CircularProgressIndicator(strokeWidth: 2),
                                                            ),
                                                          ),
                                                        ),
                                                        errorWidget: (context, url, error) => Container(
                                                          color: colorScheme.surfaceContainerHighest,
                                                          child: Icon(Icons.broken_image_outlined,
                                                              color: colorScheme.onSurfaceVariant),
                                                        ),
                                                      ),
                                                    )),
                                              ),
                                              const SizedBox(height: 12),
                                              if (isPrimary)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: colorScheme.primaryContainer,
                                                    borderRadius: BorderRadius.circular(999),
                                                  ),
                                                  child: const Text(
                                                    'Primary',
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: [
                                                  OutlinedButton(
                                                    onPressed: isUpdating || isPrimary
                                                        ? null
                                                        : () {
                                                            context.read<OfferDetailCubit>().setPrimaryPhoto(
                                                                  offerId: offer.id,
                                                                  index: index,
                                                                );
                                                          },
                                                    child: const Text('Set primary'),
                                                  ),
                                                  OutlinedButton(
                                                    onPressed: isUpdating || index == 0
                                                        ? null
                                                        : () {
                                                            context.read<OfferDetailCubit>().movePhotoLeft(
                                                                  offerId: offer.id,
                                                                  index: index,
                                                                );
                                                          },
                                                    child: const Text('Left'),
                                                  ),
                                                  OutlinedButton(
                                                    onPressed: isUpdating || index == offer.photos.length - 1
                                                        ? null
                                                        : () {
                                                            context.read<OfferDetailCubit>().movePhotoRight(
                                                                  offerId: offer.id,
                                                                  index: index,
                                                                );
                                                          },
                                                    child: const Text('Right'),
                                                  ),
                                                  FilledButton.tonal(
                                                    onPressed: isUpdating
                                                        ? null
                                                        : () {
                                                            context.read<OfferDetailCubit>().removePhoto(
                                                                  offerId: offer.id,
                                                                  index: index,
                                                                );
                                                          },
                                                    child: const Text('Remove'),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? '—' : value)),
        ],
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(value),
        ],
      ),
    );
  }
}
