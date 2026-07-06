import 'package:adoption_admin_web/core/di/injection_container.dart';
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
    return BlocProvider<OfferDetailCubit>(
      create: (_) => sl()..load(offerId),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: BlocBuilder<OfferDetailCubit, OfferDetailState>(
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
                          onPressed: () => context.go('/offers'),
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
                          onPressed: () => context.go('/offers/${offer.id}/edit'),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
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
                                        child: Image.network(
                                          offer.primaryPhoto!,
                                          height: 260,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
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
                                            color: const Color(0xFFF9FAFB),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: isPrimary ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(12),
                                                  child: Image.network(
                                                    photoUrl,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              if (isPrimary)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFDBEAFE),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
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
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 6),
          Text(value),
        ],
      ),
    );
  }
}
